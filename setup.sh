#!/bin/bash

# n8n Docker Setup Script for Cloudflare Tunnel Integration
# =================================================================

echo "🚀 Setting up n8n with Cloudflare Tunnel integration..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p data
mkdir -p backups
mkdir -p logs

# Set proper permissions
echo "🔒 Setting proper permissions..."
chmod 755 data backups logs
chmod 644 .env

# Generate a random encryption key if not set
if grep -q "your-super-secret-encryption-key-change-this-in-production" .env; then
    echo "🔐 Generating secure encryption key..."
    ENCRYPTION_KEY=$(openssl rand -base64 32)
    sed -i "s/your-super-secret-encryption-key-change-this-in-production-.*$/${ENCRYPTION_KEY}/" .env
fi

# Build and start the container
echo "🐳 Building and starting n8n container..."
docker-compose up -d --build

# Wait for container to be ready
echo "⏳ Waiting for n8n to start..."
sleep 30

# Check if container is running
if docker-compose ps | grep -q "Up"; then
    echo "✅ n8n container is running successfully!"
    echo ""
    echo "🌐 Access Information:"
    echo "   Local: http://localhost:5678"
    echo "   Cloudflare Tunnel: https://local.testingbae0000.my.id/"
    echo ""
    echo "🔑 Login Credentials:"
    echo "   Email: ${N8N_BASIC_AUTH_USER:-testingbae66@gmail.com}"
    echo "   Password: ${N8N_BASIC_AUTH_PASSWORD:-Pa\$w0rd!}"
    echo ""
    echo "📊 Container Status:"
    docker-compose ps
    echo ""
    echo "📝 Logs (last 20 lines):"
    docker-compose logs --tail=20 n8n
else
    echo "❌ Failed to start n8n container. Check logs:"
    docker-compose logs n8n
    exit 1
fi

echo ""
echo "🎉 Setup completed! n8n is now running with Cloudflare Tunnel integration."
echo "💡 Don't forget to configure your Cloudflare Tunnel to point to localhost:5678"