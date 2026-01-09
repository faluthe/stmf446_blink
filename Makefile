TARGET := stm32f446-blink
FLASH_ADDR := 0x08000000
OUTPUT_DIR := ./build
LIBS_DIR := ./third_party
CC := arm-none-eabi-gcc
LD := arm-none-eabi-gcc
OBJCOPY := arm-none-eabi-objcopy
CSTD := -std=c11
SIZE := arm-none-eabi-size
WARN := -Wall -Wextra -Wshadow -Wundef -Wdouble-promotion -Wformat=2

# Paths
CMSIS_CORE := $(LIBS_DIR)/cmsis/core
CMSIS_DEVICE := $(LIBS_DIR)/cmsis/device
STARTUP := $(LIBS_DIR)/startup_stm32f446xx.s
LDSCRIPT := $(LIBS_DIR)/STM32F446RE_FLASH.ld
INCLUDES := -I$(LIBS_DIR)/cmsis/core -I$(LIBS_DIR)/cmsis/device

# MCU Specific Flags
MCU_FLAGS := -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard

# Used in stm32f4xx.h
DEFS := -DSTM32F446xx

# GCC Flags
CFLAGS := $(CSTD) $(MCU_FLAGS) $(DEFS) $(INCLUDES) $(WARN) -O0 -g3 -ffunction-sections -fdata-sections
ASFLAGS := $(MCU_FLAGS) -g3
LDFLAGS := $(MCU_FLAGS) -Wl,--gc-sections -Wl,-Map,$(OUTPUT_DIR)/$(TARGET).map -T$(LDSCRIPT) -nostartfiles -nostdlib

SRCS := \
  	src/main.c \
  	$(CMSIS_DEVICE)/system_stm32f4xx.c

OBJS := $(SRCS:%.c=$(OUTPUT_DIR)/%.o) \
        $(OUTPUT_DIR)/$(STARTUP:.s=.o)

ELF := $(OUTPUT_DIR)/$(TARGET).elf
BIN := $(OUTPUT_DIR)/$(TARGET).bin

all: $(ELF) $(BIN)

$(ELF): $(OBJS)
	$(LD) $(OBJS) $(LDFLAGS) -o $@
	$(SIZE) $@

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@
	@ls -lh $@

$(OUTPUT_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(OUTPUT_DIR)/%.o: %.s
	@mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(ELF)

flash: all
	st-flash write $(BIN) $(FLASH_ADDR)

erase:
	st-flash erase

reset:
	st-flash reset

.PHONY: all clean flash erase reset