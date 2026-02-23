#!/usr/bin/env python3
"""
CTF HTTP Challenge - Flask Application

This is a simple Flask application that exposes HTTP endpoints for flag validation.
The flag is read from the FLAG environment variable at startup.

Usage:
    python3 app.py
    # Or with custom port:
    PORT=5000 python3 app.py

Docker:
    docker run -e FLAG="flag{example}" -p 5000:5000 ctf-http
"""

import os
import json
from flask import Flask, request, jsonify

# Initialize Flask app
app = Flask(__name__)

# Read flag from environment variable at startup
FLAG = os.environ.get('FLAG', 'flag{default_flag}')
PORT = int(os.environ.get('PORT', 5000))
HOST = '0.0.0.0'


@app.route('/', methods=['GET'])
def index():
    """
    Welcome page with instructions.
    
    Returns:
        JSON response with challenge instructions
    """
    return jsonify({
        'message': 'Welcome to the CTF Challenge!',
        'instructions': 'Submit your flag to the /check endpoint',
        'endpoint': 'POST /check',
        'format': {'flag': 'your_flag_here'},
        'example': {
            'method': 'POST',
            'url': 'http://localhost:5000/check',
            'headers': {'Content-Type': 'application/json'},
            'body': {'flag': 'flag{example}'},
            'response_success': {'correct': True, 'message': 'Flag is correct!'},
            'response_failure': {'correct': False, 'message': 'Flag is incorrect.'}
        }
    }), 200


@app.route('/status', methods=['GET'])
def status():
    """
    Health check endpoint.
    
    Returns:
        JSON response indicating server is running
    """
    return jsonify({
        'status': 'running',
        'challenge': 'HTTP Flag Submission',
        'endpoints': ['GET /', 'POST /check', 'GET /status']
    }), 200


@app.route('/check', methods=['POST'])
def check_flag():
    """
    Flag validation endpoint.
    
    Expects JSON payload: {"flag": "your_flag_here"}
    
    Returns:
        JSON response with validation result:
        - correct: boolean
        - message: descriptive message
    """
    try:
        # Parse JSON from request body
        data = request.get_json(force=True)
        
        # Validate that 'flag' field exists
        if 'flag' not in data:
            return jsonify({
                'correct': False,
                'message': 'Missing "flag" field in request body'
            }), 400
        
        # Get submitted flag and strip whitespace
        submitted_flag = str(data['flag']).strip()
        
        # Compare with actual flag
        if submitted_flag == FLAG:
            return jsonify({
                'correct': True,
                'message': 'Congratulations! You captured the flag!'
            }), 200
        else:
            return jsonify({
                'correct': False,
                'message': 'Flag is incorrect. Try again.'
            }), 200
    
    except (json.JSONDecodeError, ValueError) as e:
        return jsonify({
            'correct': False,
            'message': f'Invalid JSON format: {str(e)}'
        }), 400
    
    except Exception as e:
        return jsonify({
            'correct': False,
            'message': f'Server error: {str(e)}'
        }), 500


@app.errorhandler(404)
def not_found(error):
    """Handle 404 Not Found errors."""
    return jsonify({
        'error': 'Not Found',
        'message': 'The requested endpoint does not exist',
        'available_endpoints': ['GET /', 'POST /check', 'GET /status']
    }), 404


@app.errorhandler(405)
def method_not_allowed(error):
    """Handle 405 Method Not Allowed errors."""
    return jsonify({
        'error': 'Method Not Allowed',
        'message': f'The {request.method} method is not allowed for this endpoint'
    }), 405


@app.errorhandler(500)
def internal_error(error):
    """Handle 500 Internal Server Error."""
    return jsonify({
        'error': 'Internal Server Error',
        'message': 'An unexpected error occurred'
    }), 500


if __name__ == '__main__':
    print(f"[*] CTF Challenge Server starting on {HOST}:{PORT}")
    print(f"[*] Flag loaded from environment (length: {len(FLAG)} chars)")
    print(f"[*] Visit http://localhost:{PORT}/ for instructions")
    
    # Run Flask development server
    # For production, use a proper WSGI server like Gunicorn
    app.run(host=HOST, port=PORT, debug=False, threaded=True)
