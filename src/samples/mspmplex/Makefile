EXE = mspmplex
prefix ?= $$HOME/.local
SRC=main.go mspparser.go get_interface_other.go go.sum mspparser.go mspserial_fallback.go ports_detail.go ports_simple.go
all: $(EXE)

mspmplex: $(SRC) go.sum
	go build -ldflags "-w -s" -o $@

mspmplex.exe: $(SRC) go.sum
	GOOS=windows go build -ldflags "-w -s" -o $@

linux:	$(SRC) go.sum
	GOOS=linux go build -ldflags "-w -s" -o mspmplex.$@

freebsd: $(SRC) go.sum
	GOOS=freebsd go build -ldflags "-w -s" -o mspmplex.$@

windows: mspmplex.exe

go.sum: go.mod
	go mod tidy

clean:
	rm -f mspmplex mspmplex.exe mspmplex.linux mspmplex.freebsd go.sum

install: $(EXE)
	-install -d $(prefix)/bin
	-install -s $(EXE) $(prefix)/bin/
