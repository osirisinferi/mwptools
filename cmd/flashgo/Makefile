APP = flashgo
prefix ?= $$HOME/.local

all: $(APP)

$(APP):	$(wildcard *.go)
	-go build -ldflags "-w -s"

clean:
	go clean

install: $(APP)
	-install -d $(prefix)/bin
	-install -s $(APP) $(prefix)/bin/$(APP)
