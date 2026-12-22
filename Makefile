AS = as
LD = ld
SRC = src/server.s
OBJ = server.o
BIN = server

all: $(BIN)

$(BIN): $(OBJ)
	$(LD) $(OBJ) -o $(BIN)

$(OBJ): $(SRC)
	$(AS) $(SRC) -o $(OBJ)

clean:
	rm -f $(OBJ) $(BIN)

.PHONY: all clean

