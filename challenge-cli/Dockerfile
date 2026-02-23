FROM python:3.9-slim

# Set working directory
WORKDIR /app

# Copy server code
COPY server.py .

# Make server executable
RUN chmod +x server.py

# Default environment variable (will be overridden at runtime)
ENV FLAG=flag{default_flag}
ENV PORT=1337

# Expose port
EXPOSE 1337

# Health check (optional but recommended)
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python3 -c "import socket; s = socket.socket(); s.connect(('localhost', 1337)); s.close()" || exit 1

# Run server
CMD ["python3", "server.py"]
