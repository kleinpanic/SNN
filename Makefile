# Makefile for Spiking Neural Network Simulation

CC = gcc
CFLAGS = -Wall -Wextra -std=c99 -pedantic -O2
LIBS = -lncurses -lm
TARGET = snn
SRC = SNN.c

.PHONY: all clean debug

all: $(TARGET)

$(TARGET): $(SRC)
	$(CC) $(CFLAGS) -o $(TARGET) $(SRC) $(LIBS)

debug: CFLAGS += -g
debug: clean $(TARGET)

clean:
	rm -f $(TARGET)

