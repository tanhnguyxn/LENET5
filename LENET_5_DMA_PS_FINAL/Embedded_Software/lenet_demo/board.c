#define main original_lenet_main
#include "../lenet5_zdma.c"
#undef main
#include <stdint.h>
void board_dma_init(volatile uint32_t *regs){dma_init(regs);}
