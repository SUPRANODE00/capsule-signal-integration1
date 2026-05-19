#!/bin/bash

source "$(dirname "$0")/pil_slots.sh"

RAW_JSON="$1"

extract() {
    echo "$RAW_JSON" | sed -n "s/.*\"$1\": *\"\?\([^\",}]*\)\"\?.*/\1/p"
}

signal_id=$(extract signal_id)
channel=$(extract channel)
frequency=$(extract frequency_hz)
amplitude=$(extract amplitude)
snr_db=$(extract snr_db)
timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

snr_linear=$(awk -v s="$snr_db" 'BEGIN {print 10^(s/10)}')
throughput=$(awk -v a="$amplitude" -v f="$frequency" -v sn="$snr_linear" 'BEGIN {print a*f*sn}')

quality=$(awk -v s="$snr_db" 'BEGIN {
    base = s/20.0;
    if (base < 0) base = 0;
    if (base > 1) base = 1;
    print 0.2 + (0.8 * base);
}')

alerts=""
if awk -v s="$snr_db" 'BEGIN {exit !(s < 3)}'; then alerts+="LOW_SNR "; fi
if awk -v a="$amplitude" 'BEGIN {exit !(a <= 0)}'; then alerts+="NO_POWER "; fi

printf '{
  "PIL_SLOT_SIGNAL_PRESENT": "%s",
  "PIL_SLOT_DOMINANT_CHANNEL": "%s",
  "PIL_SLOT_EFFECTIVE_THROUGHPUT": "%s",
  "PIL_SLOT_QUALITY_SCORE": "%s",
  "PIL_SLOT_LAST_SIGNAL_ID": "%s",
  "PIL_SLOT_LAST_TIMESTAMP": "%s",
  "PIL_SYSTEM_STATUS": "STREAM_ACTIVE",
  "PIL_ALERT_FLAGS": "%s"
}\n' \
"$([ "$amplitude" != "0" ] && echo true || echo false)" \
"$channel" \
"$throughput" \
"$quality" \
"$signal_id" \
"$timestamp" \
"$alerts"
