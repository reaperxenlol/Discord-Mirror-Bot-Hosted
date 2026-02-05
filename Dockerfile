# Use Node.js 20 slim as base
FROM node:20-slim

# Install Python and system dependencies
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    gcc \
    g++ \
    libffi-dev \
    libpq-dev \
    libopus0 \
    libopus-dev \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy package files and install Node dependencies
COPY package*.json ./
RUN npm install

# Copy bot requirements and install Python dependencies
COPY bot/requirements.txt ./bot-requirements.txt
RUN pip3 install --no-cache-dir -r bot-requirements.txt --break-system-packages

# Copy the rest of the application
COPY . .

# Build the React frontend
RUN npm run build

# Expose the dashboard port
EXPOSE 5000

# Set environment variables
ENV NODE_ENV=production
ENV PORT=5000

# Start the application
# The Node.js server will automatically spawn the Python bot as per server/routes.ts
CMD ["npm", "start"]
