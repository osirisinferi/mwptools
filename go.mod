module mwptools

go 1.19

require (
	go.bug.st/serial v1.6.1 // indirect
	golang.org/x/sys v0.22.0 // indirect
)

require (
	geo v1.0.0
	github.com/mattn/go-tty v0.0.7
	serialio v1.0.0
)

require (
	github.com/creack/goselect v0.1.2 // indirect
	github.com/mattn/go-isatty v0.0.20 // indirect
	github.com/tarm/serial v0.0.0-20180830185346-98f6abe2eb07 // indirect
)

replace geo v1.0.0 => ./pkg/geo

replace serialio v1.0.0 => ./pkg/serialio
