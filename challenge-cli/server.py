#!/usr/bin/env python3
"""
CTF CLI Challenge - TCP Socket Server

This is a simple TCP socket server that accepts connections and validates flag submissions.
The flag is read from the FLAG environment variable at startup.

Usage:
    python3 server.py
    # Or with custom port:
    PORT=1337 python3 server.py

Docker:
    docker run -e FLAG="flag{example}" -p 1337:1337 ctf-cli
"""

import socket
import os
import sys
import signal
from threading import Thread

# Read flag from environment variable
FLAG = os.environ.get('FLAG', 'flag{default_flag}')
PORT = int(os.environ.get('PORT', 1337))
HOST = '0.0.0.0'

# Graceful shutdown flag
running = True


def handle_client(client_socket, client_address):
    """
    Handle individual client connections.
    
    Args:
        client_socket: The socket connection to the client
        client_address: Tuple of (host, port) for the client
    """
    try:
        # Send welcome message
        welcome_msg = b"Welcome to the CTF Challenge!\nEnter the flag: "
        client_socket.sendall(welcome_msg)
        
        # Receive flag submission (max 1024 bytes)
        received_data = client_socket.recv(1024)
        
        if not received_data:
            client_socket.close()
            return
        
        # Decode and strip whitespace
        submitted_flag = received_data.decode('utf-8', errors='ignore').strip()
        
        # Compare with actual flag
        if submitted_flag == FLAG:
            response = b"Correct! You've captured the flag.\n"
            print(f"[+] Client {client_address[0]}:{client_address[1]} submitted correct flag")
        else:
            response = b"Incorrect. Try again.\n"
            print(f"[-] Client {client_address[0]}:{client_address[1]} submitted incorrect flag")
        
        client_socket.sendall(response)
        
    except Exception as e:
        print(f"[!] Error handling client {client_address}: {e}", file=sys.stderr)
    finally:
        try:
            client_socket.close()
        except:
            pass


def start_server():
    """
    Start the CTF challenge server.
    Listens for incoming connections and spawns a thread for each client.
    """
    global running
    
    server_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server_socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    
    try:
        # Bind to host and port
        server_socket.bind((HOST, PORT))
        
        # Listen for incoming connections (max 5 queued)
        server_socket.listen(5)
        
        print(f"[*] CTF Challenge Server started on {HOST}:{PORT}")
        print(f"[*] Waiting for connections...")
        print(f"[*] Flag loaded from environment (length: {len(FLAG)} chars)")
        
        while running:
            try:
                # Accept incoming connection with timeout to allow graceful shutdown
                server_socket.settimeout(1.0)
                client_socket, client_address = server_socket.accept()
                
                # Create thread to handle client
                client_thread = Thread(
                    target=handle_client,
                    args=(client_socket, client_address),
                    daemon=True
                )
                client_thread.start()
                print(f"[+] Connection from {client_address[0]}:{client_address[1]}")
                
            except socket.timeout:
                # Timeout is expected, allows graceful shutdown check
                continue
            except Exception as e:
                if running:
                    print(f"[!] Error accepting connection: {e}", file=sys.stderr)
                
    except OSError as e:
        print(f"[!] Failed to bind to {HOST}:{PORT}: {e}", file=sys.stderr)
        sys.exit(1)
    finally:
        server_socket.close()
        print("\n[*] Server shutdown complete")


def signal_handler(sig, frame):
    """Handle SIGINT (Ctrl+C) for graceful shutdown."""
    global running
    print("\n[*] Shutting down server...")
    running = False


if __name__ == '__main__':
    # Register signal handler for graceful shutdown
    signal.signal(signal.SIGINT, signal_handler)
    
    # Start the server
    start_server()
