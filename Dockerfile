FROM python:3.10-slim

# Working Directory
WORKDIR /app

# Copy source code to working directory
COPY . app.py /app/

# Install packages from requirements.txt
# hadolint ignore=DL3013
RUN pip install --upgrade pip &&\
    pip install --trusted-host pypi.python.org -r requirements.txt

# Expose port 5000 (the port app.py listens on)
EXPOSE 5000

# Run app.py at container launch
CMD ["python", "app.py"]
