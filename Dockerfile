# 1. Use Python 3.10 as the base image
FROM python:3.10-slim

# 2. Set working directory inside container
WORKDIR /app

# 3. Copy dependency file
COPY requirements.txt .

# 4. Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# 5. Copy application source code
COPY . .

# 6. Expose application port
EXPOSE 8000

# 7. Start Django development server
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
