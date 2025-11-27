prefix ?= $(HOME)/.local
APP = mwp-serial-cap
GOFILES =

$(APP):  $(APP).go ti_simple.go
	go build -ldflags "-w -s"

install: $(APP)
	install -d $(prefix)/bin
	install $(APP) $(prefix)/bin/

clean:
	rm -f $(APP) $(APP).exe
