FROM python:3.9-slim

# Set working directory
WORKDIR /app

# Install requirements
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .

# Make app executable
RUN chmod +x app.py

# Default environment variable (will be overridden at runtime)
ENV FLAG=flag{default_flag}
ENV PORT=5000

# Expose port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python3 -c "import requests; requests.get('http://localhost:5000/status')" || exit 1

# Run Flask app
CMD ["python3", "app.py"]
