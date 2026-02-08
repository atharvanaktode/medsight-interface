#!/bin/bash

case "$1" in
  start)
    echo "Starting MedSight..."
    cd /home/ec2-user/medsight-interface/backend && nohup npm run dev > backend.log 2>&1 & echo $! > backend.pid
    sleep 2
    cd /home/ec2-user/medsight-interface && nohup npm run dev > frontend.log 2>&1 & echo $! > frontend.pid
    sleep 3
    echo "✓ Backend started (PID: $(cat backend/backend.pid))"
    echo "✓ Frontend started (PID: $(cat frontend.pid))"
    echo "Access at: http://$(curl -s ifconfig.me):8081"
    ;;
  
  stop)
    echo "Stopping MedSight..."
    pkill -f "tsx watch server.ts" && echo "✓ Backend stopped"
    pkill -f "vite" && echo "✓ Frontend stopped"
    ;;
  
  status)
    echo "Checking MedSight status..."
    if pgrep -f "tsx watch server.ts" > /dev/null; then
      echo "✓ Backend: Running on port 3001"
    else
      echo "✗ Backend: Not running"
    fi
    
    if pgrep -f "vite" > /dev/null; then
      echo "✓ Frontend: Running on port 8081"
      echo "  URL: http://$(curl -s ifconfig.me):8081"
    else
      echo "✗ Frontend: Not running"
    fi
    ;;
  
  restart)
    $0 stop
    sleep 2
    $0 start
    ;;
  
  logs)
    echo "=== Backend Logs ==="
    tail -20 /home/ec2-user/medsight-interface/backend/backend.log
    echo ""
    echo "=== Frontend Logs ==="
    tail -20 /home/ec2-user/medsight-interface/frontend.log
    ;;
  
  *)
    echo "Usage: $0 {start|stop|status|restart|logs}"
    exit 1
    ;;
esac
