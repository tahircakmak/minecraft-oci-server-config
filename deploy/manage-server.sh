#!/bin/bash
# Manual server management script for troubleshooting and maintenance

set -e

# Configuration
MINECRAFT_USER="minecraft"
MINECRAFT_DIR="/opt/minecraft"
SERVICE_NAME="purpur"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root or with sudo"
        exit 1
    fi
}

# Server status
status() {
    log_info "Checking Minecraft server status..."
    systemctl status $SERVICE_NAME --no-pager || true
    
    if systemctl is-active --quiet $SERVICE_NAME; then
        log_info "Server is running"
    else
        log_warn "Server is not running"
    fi
}

# Start server
start() {
    log_info "Starting Minecraft server..."
    systemctl start $SERVICE_NAME
    sleep 5
    status
}

# Stop server
stop() {
    log_info "Stopping Minecraft server..."
    systemctl stop $SERVICE_NAME
    log_info "Server stopped"
}

# Restart server
restart() {
    log_info "Restarting Minecraft server..."
    systemctl restart $SERVICE_NAME
    sleep 5
    status
}

# Show logs
logs() {
    log_info "Showing server logs (press Ctrl+C to exit)..."
    journalctl -u $SERVICE_NAME -f
}

# Show recent logs
recent_logs() {
    log_info "Showing recent server logs..."
    journalctl -u $SERVICE_NAME --no-pager -n 50
}

# Update Purpur server
update() {
    log_info "Updating Purpur server..."
    
    if systemctl is-active --quiet $SERVICE_NAME; then
        log_info "Stopping server for update..."
        systemctl stop $SERVICE_NAME
        RESTART_AFTER=true
    else
        RESTART_AFTER=false
    fi
    
    # Backup current jar
    if [[ -f "$MINECRAFT_DIR/purpur.jar" ]]; then
        log_info "Creating backup of current server..."
        sudo -u $MINECRAFT_USER cp "$MINECRAFT_DIR/purpur.jar" "$MINECRAFT_DIR/purpur.jar.backup.$(date +%Y%m%d_%H%M%S)"
    fi
    
    # Run update script
    sudo -u $MINECRAFT_USER "$MINECRAFT_DIR/download-purpur.sh"
    
    if [[ $RESTART_AFTER == true ]]; then
        log_info "Restarting server..."
        systemctl start $SERVICE_NAME
        sleep 5
        status
    fi
    
    log_info "Update completed!"
}

# Backup server data
backup() {
    local backup_dir="/opt/minecraft/backups"
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="minecraft_backup_$timestamp.tar.gz"
    
    log_info "Creating server backup..."
    
    # Create backup directory
    mkdir -p "$backup_dir"
    
    # Stop server for consistent backup
    local was_running=false
    if systemctl is-active --quiet $SERVICE_NAME; then
        log_info "Stopping server for backup..."
        systemctl stop $SERVICE_NAME
        was_running=true
    fi
    
    # Create backup (exclude backups directory and jar files)
    log_info "Creating backup archive: $backup_file"
    tar -czf "$backup_dir/$backup_file" -C "$MINECRAFT_DIR" \
        --exclude="backups" \
        --exclude="*.jar.backup.*" \
        --exclude="logs/*.log.*" \
        .
    
    # Restart server if it was running
    if [[ $was_running == true ]]; then
        log_info "Restarting server..."
        systemctl start $SERVICE_NAME
    fi
    
    log_info "Backup created: $backup_dir/$backup_file"
    
    # Clean old backups (keep last 7)
    log_info "Cleaning old backups (keeping last 7)..."
    cd "$backup_dir"
    ls -t minecraft_backup_*.tar.gz | tail -n +8 | xargs -r rm -f
    
    log_info "Backup completed!"
}

# Server console access
console() {
    log_info "Accessing server console..."
    log_info "Note: This will show logs. To send commands, use 'echo \"command\" | systemd-run --uid=minecraft --gid=minecraft socat - UNIX-CONNECT:/tmp/minecraft.sock'"
    journalctl -u $SERVICE_NAME -f
}

# Show server info
info() {
    log_info "=== Minecraft Server Information ==="
    echo "Service: $SERVICE_NAME"
    echo "User: $MINECRAFT_USER"
    echo "Directory: $MINECRAFT_DIR"
    echo "Status: $(systemctl is-active $SERVICE_NAME)"
    echo "Enabled: $(systemctl is-enabled $SERVICE_NAME)"
    
    if [[ -f "$MINECRAFT_DIR/server.properties" ]]; then
        echo "Port: $(grep '^server-port=' "$MINECRAFT_DIR/server.properties" | cut -d'=' -f2)"
        echo "Max Players: $(grep '^max-players=' "$MINECRAFT_DIR/server.properties" | cut -d'=' -f2)"
        echo "Gamemode: $(grep '^gamemode=' "$MINECRAFT_DIR/server.properties" | cut -d'=' -f2)"
    fi
    
    echo "Public IP: $(curl -s http://checkip.amazonaws.com 2>/dev/null || echo 'Unable to fetch')"
    
    if [[ -f "$MINECRAFT_DIR/purpur.jar" ]]; then
        echo "Server Jar: Present"
        echo "Jar Size: $(du -h "$MINECRAFT_DIR/purpur.jar" | cut -f1)"
    else
        echo "Server Jar: Missing"
    fi
    
    echo "Disk Usage:"
    du -sh "$MINECRAFT_DIR"
    
    echo "Recent Performance:"
    journalctl -u $SERVICE_NAME --since "1 hour ago" | grep -i "tps\|lag\|performance" | tail -5 || echo "No performance data found"
}

# Help
usage() {
    echo "Minecraft Server Management Script"
    echo
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  status      Show server status"
    echo "  start       Start the server"
    echo "  stop        Stop the server"
    echo "  restart     Restart the server"
    echo "  logs        Show live server logs"
    echo "  recent      Show recent logs"
    echo "  update      Update Purpur server"
    echo "  backup      Create server backup"
    echo "  console     Access server console (logs)"
    echo "  info        Show server information"
    echo "  help        Show this help message"
    echo
}

# Main script logic
check_root

case "${1:-}" in
    "status")
        status
        ;;
    "start")
        start
        ;;
    "stop")
        stop
        ;;
    "restart")
        restart
        ;;
    "logs")
        logs
        ;;
    "recent")
        recent_logs
        ;;
    "update")
        update
        ;;
    "backup")
        backup
        ;;
    "console")
        console
        ;;
    "info")
        info
        ;;
    "help"|"--help"|"-h")
        usage
        ;;
    *)
        log_error "Unknown command: ${1:-}"
        echo
        usage
        exit 1
        ;;
esac