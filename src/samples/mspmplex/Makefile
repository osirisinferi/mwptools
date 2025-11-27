EXE = mspmplex
prefix ?= $$HOME/.local
SRC=main.go mspparser.go get_interface_other.go
all: $(EXE)

mspmplex: $(SRC)
	go build -ldflags "-w -s" -o $@

mspmplex.exe: $(SRC)
	GOOS=windows go build -ldflags "-w -s" -o $@

linux:	$(SRC)
	GOOS=linux go build -ldflags "-w -s" -o mspmplex.$@

freebsd: $(SRC)
	GOOS=freebsd go build -ldflags "-w -s" -o mspmplex.$@

windows: mspmplex.exe

clean:
	rm -f mspmplex mspmplex.exe mspmplex.linux mspmplex.freebsd

install: $(EXE)
	-install -d $(prefix)/bin
	-install -s $(EXE) $(prefix)/bin/
