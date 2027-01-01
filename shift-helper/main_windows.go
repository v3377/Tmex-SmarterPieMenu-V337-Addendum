package main

import (
	"fmt"
	"path/filepath"
	"syscall"
	"time"
	"unsafe"
)

var (
	user       = syscall.NewLazyDLL("user32.dll")
	foreground = user.NewProc("GetForegroundWindow")
	owner      = user.NewProc("GetWindowThreadProcessId")
	shiftState = user.NewProc("GetAsyncKeyState")
	post       = user.NewProc("PostMessageW")
	mapKey     = user.NewProc("MapVirtualKeyW")
	queryName  = syscall.NewLazyDLL("kernel32.dll").NewProc("QueryFullProcessImageNameW")
)

func processName(pid uint32) string {
	h, err := syscall.OpenProcess(0x1000, false, pid) // PROCESS_QUERY_LIMITED_INFORMATION
	if err != nil {
		return ""
	}
	defer syscall.CloseHandle(h)
	buf := make([]uint16, 32768)
	size := uint32(len(buf))
	ok, _, _ := queryName.Call(uintptr(h), 0, uintptr(unsafe.Pointer(&buf[0])), uintptr(unsafe.Pointer(&size)))
	if ok == 0 {
		return ""
	}
	return filepath.Base(syscall.UTF16ToString(buf[:size]))
}

func send(window uintptr, key int) {
	// Post only to this game window. Do not send system-wide keyboard input.
	scan, _, _ := mapKey.Call(uintptr(key), 0)
	flags := (scan&255)<<16 | 1
	down, _, err := post.Call(window, 0x100, uintptr(key), flags)
	if down == 0 {
		fmt.Println("Game window rejected signal:", err)
		return
	}
	post.Call(window, 0x101, uintptr(key), flags|0xc0000000)
}

func main() {
	fmt.Println("Smarter Pie Menu Q7 - close this window to stop. Waiting for The Sims 4...")
	var previous uintptr
	var previousPID uint32
	var game bool
	var r relay
	tick := time.NewTicker(10 * time.Millisecond)
	defer tick.Stop()
	for now := range tick.C {
		w, _, _ := foreground.Call()
		var pid uint32
		if w != 0 {
			owner.Call(w, uintptr(unsafe.Pointer(&pid)))
		}
		if w != previous || pid != previousPID {
			previous, previousPID = w, pid
			wasGame := game
			game = pid != 0 && isGame(processName(pid))
			if game {
				fmt.Println("Game focused. Shift relay active.")
			} else if wasGame {
				fmt.Println("Paused outside the game.")
			}
		}
		if !game {
			r.update(now, 0, false)
			continue
		}
		state, _, _ := shiftState.Call(0x10) // VK_SHIFT only
		down := state&0x8000 != 0
		if down != r.held {
			if down {
				fmt.Println("Shift held")
			} else {
				fmt.Println("Shift released")
			}
		}
		if key := r.update(now, w, down); key != 0 {
			send(w, key)
		}
	}
}
