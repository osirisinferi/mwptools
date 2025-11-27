prefix ?= $(HOME)/.local
APP = mwp-log-replay

$(APP):  $(APP).go
	go build -ldflags "-w -s"

install: $(APP)
	install -d $(prefix)/bin
	install $(APP) $(prefix)/bin/

clean:
	rm -f $(APP) $(APP).exe
