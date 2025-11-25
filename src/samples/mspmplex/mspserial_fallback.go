//go:build netbsd || illumos || dragonfly

package main

import (
	"github.com/tarm/serial"
	"log"
)

type MSPSerial struct {
	SerDev
}

func NewMSPSerial(name string, baud int) (*MSPSerial, error) {
	p, err := serial.OpenPort(&serial.Config{Name: name, Baud: baud})
	if err != nil {
		log.Fatal(err)
	}
	return &MSPSerial{p}, err
}

func (m *MSPSerial) MSPClose() {
	m.SerDev.Close()
}
