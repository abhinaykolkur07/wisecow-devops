#!/usr/bin/env bash

SRVPORT="${SRVPORT:-4499}"
RSPFILE=/tmp/wisecow_response

handle_request() {
    # Read the request line and all headers, up to the blank line
    while IFS= read -r line; do
        line=${line%$'\r'}
        [ -z "$line" ] && break
        echo "$line"
    done

    body="<pre>$(fortune | cowsay)</pre>"
    length=$(printf '%s' "$body" | wc -c)

    printf 'HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %s\r\nConnection: close\r\n\r\n%s' \
        "$length" "$body" > "$RSPFILE"

    # Keep the pipe from nc open until the client disconnects, or the reply is lost
    cat > /dev/null
}

prerequisites() {
    for cmd in cowsay fortune nc; do
        command -v "$cmd" >/dev/null 2>&1 || { echo "Install prerequisites: $cmd is missing."; exit 1; }
    done
}

main() {
    prerequisites
    rm -f "$RSPFILE"
    mkfifo "$RSPFILE"
    echo "Wisdom served on port=$SRVPORT..."

    while true; do
        cat "$RSPFILE" | nc -lN "$SRVPORT" | handle_request
        sleep 0.01
    done
}

main
