package main

import (
	"strings"
	"time"
)

const (
	heldKey     = 124 // F13
	releasedKey = 125 // F14
)

func isGame(name string) bool {
	switch strings.ToLower(name) {
	case "ts4_x64.exe", "ts4_dx9_x64.exe", "ts4.exe":
		return true
	}
	return false
}

type relay struct {
	window uintptr
	held   bool
	last   time.Time
}

// Send a heartbeat while held so a newly opened menu sees Shift, and stale
// state in the menu can time out even if focus switches before key release.
func (r *relay) update(now time.Time, window uintptr, down bool) int {
	if window == 0 {
		*r = relay{}
		return 0
	}
	if r.window != window {
		*r = relay{window: window}
	}
	if down && (!r.held || now.Sub(r.last) >= 250*time.Millisecond) {
		r.held = true
		r.last = now
		return heldKey
	}
	if !down && r.held {
		r.held = false
		return releasedKey
	}
	return 0
}
