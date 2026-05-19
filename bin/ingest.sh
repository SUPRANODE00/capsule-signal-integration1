#!/bin/bash
RAW=$(cat "$1")
"$(dirname "$0")/signal_bridge.sh" "$RAW"
