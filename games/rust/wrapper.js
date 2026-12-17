#!/usr/bin/env node
const { spawn } = require('node:child_process')
const { appendFileSync, writeFileSync } = require('node:fs')
const { createInterface } = require('node:readline')

const { RCON_IP = '127.0.0.1', RCON_PORT, RCON_PASS } = process.env
const command = process.argv[2]
if (!command) process.exit(1)

const game = spawn('/bin/bash', ['-c', command], { stdio: ['ignore', 'inherit', 'inherit'] })
game.on('error', error => {
  console.error(error.message)
  process.exit(1)
})
game.on('exit', (code, signal) => {
  process.exit(code ?? (128 + require('node:os').constants.signals[signal]))
})

// Tini forwards signals to the whole process group. Wait for the server to exit.
process.on('SIGTERM', () => {})
process.on('SIGINT', () => {})
writeFileSync('latest.log', '')
let socket
function send(command) {
  if (socket?.readyState === WebSocket.OPEN) {
    socket.send(JSON.stringify({ Identifier: -1, Message: command, Name: 'WebRcon' }))
  } else if (command === 'quit') {
    game.kill('SIGTERM')
  } else {
    console.error('Waiting for Rust RCON')
  }
}
createInterface({ input: process.stdin }).on('line', send)
function connect() {
  socket = new WebSocket('ws://' + RCON_IP + ':' + RCON_PORT + '/' + encodeURIComponent(RCON_PASS))
  socket.onopen = () => send('status')
  socket.onclose = () => setTimeout(connect, 5000)
  socket.onerror = () => socket.close()
  socket.onmessage = ({ data }) => {
    try {
      const { Message } = JSON.parse(data)
      if (!Message) return
      console.log(Message)
      appendFileSync('latest.log', Message + '\n')
    } catch (error) {
      console.error('Rust RCON message failed:', error.message)
    }
  }
}
connect()
