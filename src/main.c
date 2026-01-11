#include "stm32f4xx.h"

static void delay(volatile uint32_t count)
{
    while (--count)
    {
        __asm__("nop");
    }
}

int main()
{
    // Enable clock for GPIOA
    RCC->AHB1ENR |= RCC_AHB1ENR_GPIOAEN;

    // Set PA5 as output
    GPIOA->MODER &= ~GPIO_MODER_MODER5_Msk;
    GPIOA->MODER |= GPIO_MODER_MODER5_0;

    while (1)
    {
        GPIOA->ODR ^= GPIO_ODR_OD5; // Toggle PA5
        delay(1000000);
    }
}
