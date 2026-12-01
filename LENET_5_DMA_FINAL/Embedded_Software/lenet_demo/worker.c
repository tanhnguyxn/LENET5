// Build inside Embedded_Software/demo/. The board's working driver stays intact.
#define _GNU_SOURCE
#include <stdint.h>
#include <inttypes.h>
#include <time.h>
#include <sys/file.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <unistd.h>

#define DEMO_IP  UINT64_C(0xa0000000)
#define DEMO_DDR UINT64_C(0x800010000)
static volatile uint32_t *hp, *hd, *hs;
static uint16_t words_buf[10][30720], sample_img[784], golden10[10], zeros[30720];
static const char *bn[]={"conv1_weight","conv2_weight","fc1_weight","fc2_weight",
 "fc3_weight","conv1_bias","conv2_bias","fc1_bias","fc2_bias","fc3_bias"};
static const unsigned count[]={150,2400,30720,10080,840,6,16,120,84,10};
static const unsigned off[]={0x20000,0x30000,0x40000,0x50000,0x60000,
 0x70000,0x71000,0x72000,0x73000,0x74000};

extern void board_dma_init(volatile uint32_t *);
static void bad(const char *s){fprintf(stderr,"DEMO ERROR: %s\n",s);exit(1);}
static uint64_t ns_now(void){
 struct timespec t;
 if(clock_gettime(CLOCK_MONOTONIC_RAW,&t)) bad("clock");
 return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;
}
static void fence_io(void){
#if defined(__aarch64__)
 __asm__ volatile("dsb sy" ::: "memory");
#else
 __sync_synchronize();
#endif
}
static void *demo_map(int fd,uint64_t addr,size_t bytes){
 void *p=mmap(NULL,bytes,PROT_READ|PROT_WRITE,MAP_SHARED,fd,(off_t)addr);
 if(p==MAP_FAILED){perror("mmap");exit(1);} return p;
}
static void hexfile(const char *dir,const char *name,uint16_t *v,unsigned n){
 char path[1024],s[32],*e;
 if(snprintf(path,sizeof path,"%s/%s.hex",dir,name)>=(int)sizeof path) bad("path");
 FILE *f=fopen(path,"r"); if(!f){perror(path);exit(1);}
 for(unsigned i=0;i<n;i++){
  if(fscanf(f,"%31s",s)!=1) bad(path);
  unsigned long a=strtoul(s,&e,16);
  if(*e||a>65535) bad(path);
  v[i]=(uint16_t)a;
 }
 if(fscanf(f,"%31s",s)==1) bad(path);
 fclose(f);
}
// All current tensors contain an even number of 16-bit elements.
static void send_block(int dma,unsigned dest,const uint16_t *v,unsigned n){
 if((n&1)||n>32768||dest+2*n>0x80000) bad("block size");
 volatile uint32_t *out=dma?hs:hp+dest/4;
 for(unsigned i=0;i<n;i+=2)
  out[i/2]=(uint32_t)v[i]|((uint32_t)v[i+1]<<16);
 fence_io();
 if(!dma) return;
 unsigned before=hd[0x11c/4]&3;
 if(before==1||before==2) bad("GDMA active before transfer");
 hd[0x100/4]=0xfff;
 hd[0x128/4]=(uint32_t)DEMO_DDR; hd[0x12c/4]=(uint32_t)(DEMO_DDR>>32);
 hd[0x130/4]=2*n; hd[0x134/4]=0;
 hd[0x138/4]=(uint32_t)(DEMO_IP+dest); hd[0x13c/4]=0;
 hd[0x140/4]=2*n; hd[0x144/4]=0;
 fence_io(); hd[0x200/4]=1; fence_io();
 uint64_t end=ns_now()+2000000000ULL;
 for(;;){
  unsigned irq=hd[0x100/4], st=hd[0x11c/4]&3;
  if((irq&0xbf9)||st==3){
   fprintf(stderr,"ISR=%08x STATUS=%u\n",irq,st);bad("GDMA transfer");
  }
  if((irq&0x400)&&st==0) break;
  if(ns_now()>end) bad("GDMA timeout");
 }
 fence_io();
}
static void model(int dma,int blank){
 for(unsigned j=0;j<10;j++) send_block(dma,off[j],blank?zeros:words_buf[j],count[j]);
}
static void infer(int dma,int full,int blank,const uint16_t *img,int check){
 if(hp[0]&1) bad("RTL already busy");
 uint64_t t0=ns_now();
 if(full) model(dma,blank);
 send_block(dma,0x10000,img,784);
 (void)hp[0x30/4]; fence_io(); // Same-device readback after writes.
 uint64_t t1=ns_now();
 hp[0]=1; fence_io();
 uint64_t end=t1+2000000000ULL;
 // START clears old DONE in this RTL; ordered status read follows START.
 while((hp[0]&3)!=2) if(ns_now()>end) bad("RTL DONE timeout");
 unsigned pred=hp[0x10/4], cycles=hp[0x20/4], digit=(pred>>16)&15;
 uint16_t l[10];
 for(unsigned i=0;i<5;i++){
  uint32_t pair=hp[0x100/4+i]; l[2*i]=(uint16_t)pair;l[2*i+1]=pair>>16;
 }
 fence_io();
 uint64_t t2=ns_now();
 if(digit>9||l[digit]!=(uint16_t)pred||!cycles) bad("inconsistent RTL result");
 if(check && memcmp(l,blank?zeros:golden10,sizeof l)) bad("10 logits mismatch");
 printf("RESULT %u %d %u %.3f %.3f",digit,(int)(int16_t)pred,cycles,
        (t1-t0)/1e3,(t2-t0)/1e3);
 for(unsigned i=0;i<10;i++) printf(" %04x",(unsigned)l[i]);
 puts(""); fflush(stdout);
}
int main(int argc,char **argv){
 if(argc!=3) bad("usage: worker pio|zdma HEX_DIR");
 int dma=!strcmp(argv[1],"zdma");
 if(!dma&&strcmp(argv[1],"pio")) bad("mode");
 int lk=open("/run/lenet5-demo.lock",O_CREAT|O_RDWR|O_NOFOLLOW,0600);
 if(lk<0||flock(lk,LOCK_EX|LOCK_NB)) bad("another demo owns IP");
 for(unsigned i=0;i<10;i++) hexfile(argv[2],bn[i],words_buf[i],count[i]);
 hexfile(argv[2],"sample_input",sample_img,784);hexfile(argv[2],"sample_logits",golden10,10);
 int fd=open("/dev/mem",O_RDWR|O_SYNC);if(fd<0){perror("/dev/mem");return 1;}
 hp=demo_map(fd,DEMO_IP,0x80000);
 if(hp[0x30/4]!=0x4c4e1281|| (hp[0]&1)) bad("wrong IP or core busy");
 if(dma){
  hd=demo_map(fd,0xfd500000,4096); hs=demo_map(fd,DEMO_DDR,65536); board_dma_init(hd);
 }
 close(fd);
 // Prove model writes work even when the previous run left correct weights.
 infer(dma,1,1,sample_img,1);
 infer(dma,1,0,sample_img,1);
 // Leave a different image in RAM before the next sample transfer.
 infer(dma,0,0,zeros,0);
 puts("READY");fflush(stdout);
 for(int op;(op=getchar())!=EOF;){
  if(op=='S'||op=='F') infer(dma,op=='F',0,sample_img,1);
  else if(op=='Z') infer(dma,0,0,zeros,0);
  else if(op=='D'){
   unsigned char gray[784];uint16_t img[784];
   if(fread(gray,1,784,stdin)!=784) bad("short frame");
   for(unsigned i=0;i<784;i++) img[i]=(gray[i]*256u+127u)/255u;
   infer(dma,0,0,img,0);
  }else bad("unknown command");
 }
 return 0;
}
