# Language Examples

Code examples in multiple programming languages for creating CTF challenges.

## Table of Contents

1. [Python Flask (HTTP)](#python-flask-http)
2. [Node.js Express (HTTP)](#nodejs-express-http)
3. [Go (HTTP)](#go-http)
4. [Node.js CLI (TCP Socket)](#nodejs-cli-tcp-socket)
5. [Rust (HTTP)](#rust-http)
6. [Java Spring Boot (HTTP)](#java-spring-boot-http)

## Python Flask (HTTP)

**Framework**: Flask
**Dependencies**: Flask, Werkzeug

```python
#!/usr/bin/env python3
from flask import Flask, request, jsonify
import os

app = Flask(__name__)
FLAG = os.environ.get('FLAG', 'flag{default}')
PORT = int(os.environ.get('PORT', 5000))

@app.route('/check', methods=['POST'])
def check_flag():
    try:
        data = request.get_json()
        if 'flag' not in data:
            return jsonify({'error': 'Missing flag field'}), 400
        
        submitted = data['flag'].strip()
        return jsonify({
            'correct': submitted == FLAG,
            'message': 'Correct!' if submitted == FLAG else 'Try again'
        }), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=PORT, debug=False)
```

**Dockerfile**:
```dockerfile
FROM python:3.9-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
ENV FLAG=flag{default}
ENV PORT=5000
EXPOSE 5000
CMD ["python3", "app.py"]
```

**requirements.txt**:
```
Flask==2.3.3
```

## Node.js Express (HTTP)

**Framework**: Express
**Dependencies**: express

```javascript
const express = require('express');
const app = express();

const FLAG = process.env.FLAG || 'flag{default}';
const PORT = process.env.PORT || 5000;

app.use(express.json());

app.post('/check', (req, res) => {
    try {
        if (!req.body.flag) {
            return res.status(400).json({ error: 'Missing flag field' });
        }
        
        const submitted = req.body.flag.trim();
        const correct = submitted === FLAG;
        
        res.json({
            correct: correct,
            message: correct ? 'Correct!' : 'Try again'
        });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/status', (req, res) => {
    res.json({ status: 'running' });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Challenge server running on port ${PORT}`);
});
```

**Dockerfile**:
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package.json .
RUN npm install --production
COPY app.js .
ENV FLAG=flag{default}
ENV PORT=5000
EXPOSE 5000
CMD ["node", "app.js"]
```

**package.json**:
```json
{
  "name": "ctf-challenge",
  "version": "1.0.0",
  "main": "app.js",
  "dependencies": {
    "express": "^4.18.2"
  }
}
```

## Go (HTTP)

**Framework**: net/http (standard library)

```go
package main

import (
    "encoding/json"
    "fmt"
    "log"
    "net/http"
    "os"
    "strconv"
    "strings"
)

var FLAG string
var PORT int

type FlagSubmission struct {
    Flag string `json:"flag"`
}

type Response struct {
    Correct bool   `json:"correct"`
    Message string `json:"message"`
}

func init() {
    FLAG = os.Getenv("FLAG")
    if FLAG == "" {
        FLAG = "flag{default}"
    }
    
    portStr := os.Getenv("PORT")
    if portStr == "" {
        portStr = "5000"
    }
    PORT, _ = strconv.Atoi(portStr)
}

func handleCheck(w http.ResponseWriter, r *http.Request) {
    if r.Method != http.MethodPost {
        http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
        return
    }
    
    var submission FlagSubmission
    if err := json.NewDecoder(r.Body).Decode(&submission); err != nil {
        w.Header().Set("Content-Type", "application/json")
        w.WriteHeader(http.StatusBadRequest)
        json.NewEncoder(w).Encode(map[string]interface{}{
            "error": "Invalid JSON",
        })
        return
    }
    
    submitted := strings.TrimSpace(submission.Flag)
    correct := submitted == FLAG
    
    w.Header().Set("Content-Type", "application/json")
    response := Response{
        Correct: correct,
        Message: map[bool]string{true: "Correct!", false: "Try again"}[correct],
    }
    json.NewEncoder(w).Encode(response)
}

func handleStatus(w http.ResponseWriter, r *http.Request) {
    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(map[string]interface{}{
        "status": "running",
    })
}

func main() {
    http.HandleFunc("/check", handleCheck)
    http.HandleFunc("/status", handleStatus)
    
    addr := fmt.Sprintf("0.0.0.0:%d", PORT)
    log.Printf("Server running on %s", addr)
    log.Fatal(http.ListenAndServe(addr, nil))
}
```

**Dockerfile**:
```dockerfile
FROM golang:1.20-alpine AS builder
WORKDIR /app
COPY app.go .
RUN go build -o challenge app.go

FROM alpine:latest
WORKDIR /app
COPY --from=builder /app/challenge .
ENV FLAG=flag{default}
ENV PORT=5000
EXPOSE 5000
CMD ["./challenge"]
```

## Node.js CLI (TCP Socket)

**Framework**: Node.js net module

```javascript
const net = require('net');
const readline = require('readline');

const FLAG = process.env.FLAG || 'flag{default}';
const PORT = process.env.PORT || 1337;

const server = net.createServer((socket) => {
    socket.write('Welcome to the CTF Challenge!\nEnter the flag: ');
    
    const rl = readline.createInterface({
        input: socket,
        output: socket
    });
    
    rl.once('line', (input) => {
        const submitted = input.trim();
        
        if (submitted === FLAG) {
            socket.write("Correct! You've captured the flag.\n");
            console.log(`[+] Client ${socket.remoteAddress}:${socket.remotePort} submitted correct flag`);
        } else {
            socket.write("Incorrect. Try again.\n");
            console.log(`[-] Client ${socket.remoteAddress}:${socket.remotePort} submitted incorrect flag`);
        }
        
        socket.end();
    });
    
    socket.on('error', (err) => {
        console.error(`[!] Error: ${err.message}`);
    });
});

server.listen(PORT, '0.0.0.0', () => {
    console.log(`[*] CTF Challenge Server started on 0.0.0.0:${PORT}`);
    console.log(`[*] Flag loaded from environment (length: ${FLAG.length} chars)`);
});

process.on('SIGINT', () => {
    console.log('\n[*] Shutting down server...');
    server.close();
});
```

**Dockerfile**:
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY app.js .
ENV FLAG=flag{default}
ENV PORT=1337
EXPOSE 1337
CMD ["node", "app.js"]
```

## Rust (HTTP)

**Framework**: Actix-web

```rust
use actix_web::{web, App, HttpServer, HttpResponse};
use serde::{Deserialize, Serialize};
use std::env;
use std::sync::Mutex;

#[derive(Debug, Serialize, Deserialize)]
struct FlagSubmission {
    flag: String,
}

#[derive(Debug, Serialize)]
struct Response {
    correct: bool,
    message: String,
}

async fn check_flag(
    submission: web::Json<FlagSubmission>,
    flag: web::Data<Mutex<String>>,
) -> HttpResponse {
    let flag = flag.lock().unwrap();
    let submitted = submission.flag.trim();
    let correct = submitted == flag.as_str();
    
    let response = Response {
        correct,
        message: if correct {
            "Correct!".to_string()
        } else {
            "Try again".to_string()
        },
    };
    
    HttpResponse::Ok().json(response)
}

async fn status() -> HttpResponse {
    HttpResponse::Ok().json(serde_json::json!({
        "status": "running"
    }))
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let flag = env::var("FLAG").unwrap_or_else(|_| "flag{default}".to_string());
    let port = env::var("PORT")
        .unwrap_or_else(|_| "5000".to_string())
        .parse::<u16>()
        .unwrap_or(5000);
    
    let flag_data = web::Data::new(Mutex::new(flag));
    
    println!("[*] CTF Challenge Server starting on 0.0.0.0:{}", port);
    
    HttpServer::new(move || {
        App::new()
            .app_data(flag_data.clone())
            .route("/check", web::post().to(check_flag))
            .route("/status", web::get().to(status))
    })
    .bind(format!("0.0.0.0:{}", port))?
    .run()
    .await
}
```

**Dockerfile**:
```dockerfile
FROM rust:1.70 as builder
WORKDIR /app
COPY Cargo.toml Cargo.lock .
COPY src src
RUN cargo build --release

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=builder /app/target/release/challenge .
ENV FLAG=flag{default}
ENV PORT=5000
EXPOSE 5000
CMD ["./challenge"]
```

**Cargo.toml**:
```toml
[package]
name = "ctf-challenge"
version = "0.1.0"
edition = "2021"

[dependencies]
actix-web = "4.4"
tokio = { version = "1", features = ["full"] }
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
```

## Java Spring Boot (HTTP)

**Framework**: Spring Boot
**Dependencies**: Spring Web

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.annotation.Value;

@SpringBootApplication
public class CtfChallengeApplication {
    public static void main(String[] args) {
        SpringApplication.run(CtfChallengeApplication.class, args);
    }
}

@RestController
class ChallengeController {
    @Value("${FLAG:flag{default}}")
    private String flag;
    
    @PostMapping("/check")
    public CheckResponse checkFlag(@RequestBody FlagSubmission submission) {
        String submitted = submission.getFlag().trim();
        boolean correct = submitted.equals(flag);
        
        return new CheckResponse(
            correct,
            correct ? "Correct!" : "Try again"
        );
    }
    
    @GetMapping("/status")
    public StatusResponse status() {
        return new StatusResponse("running");
    }
}

class FlagSubmission {
    private String flag;
    
    public String getFlag() {
        return flag;
    }
    
    public void setFlag(String flag) {
        this.flag = flag;
    }
}

class CheckResponse {
    private boolean correct;
    private String message;
    
    public CheckResponse(boolean correct, String message) {
        this.correct = correct;
        this.message = message;
    }
    
    public boolean isCorrect() {
        return correct;
    }
    
    public String getMessage() {
        return message;
    }
}

class StatusResponse {
    private String status;
    
    public StatusResponse(String status) {
        this.status = status;
    }
    
    public String getStatus() {
        return status;
    }
}
```

**Dockerfile**:
```dockerfile
FROM maven:3.9-eclipse-temurin-17 as builder
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
ENV FLAG=flag{default}
ENV PORT=5000
EXPOSE 5000
CMD ["java", "-jar", "app.jar"]
```

**pom.xml** (snippet):
```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
</dependencies>
```

**application.properties**:
```properties
server.port=${PORT:5000}
FLAG=${FLAG:flag{default}}
spring.application.name=ctf-challenge
```

## General Best Practices

### Reading the FLAG

Every language example reads `FLAG` from environment:

```bash
# Python
FLAG = os.environ.get('FLAG')

# Node.js
const FLAG = process.env.FLAG

# Go
FLAG := os.Getenv("FLAG")

# Rust
let flag = env::var("FLAG")

# Java
@Value("${FLAG}")
private String flag;

# Bash
FLAG="${FLAG:-flag{default}}"
```

### Port Configuration

All examples support `PORT` environment variable for flexibility:

```bash
docker run -e FLAG="flag{x}" -e PORT=2000 -p 2000:2000 image
```

### Error Handling

Always handle errors gracefully:

```javascript
// Don't let errors crash the server
try {
    // process request
} catch (err) {
    res.status(500).json({ error: 'Server error' });
}
```

### Logging

Log important events (but never the flag):

```javascript
console.log(`[+] Correct submission from ${ip}`);
console.log(`[-] Incorrect submission from ${ip}`);
console.error(`[!] Error: ${err}`);
```

## Next Steps

- Choose your preferred language
- Copy the example code
- Customize for your challenge
- See [DEVELOPMENT.md](DEVELOPMENT.md) for detailed guidance
- Review [TESTING.md](TESTING.md) for testing strategies
