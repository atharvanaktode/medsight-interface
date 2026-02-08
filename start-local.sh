#!/bin/bash

# Start backend in background
echo "Starting backend on port 3001..."
cd /home/ec2-user/medsight-interface/backend
npm run dev &
BACKEND_PID=$!

# Wait a bit for backend to start
sleep 3

# Start frontend
echo "Starting frontend on port 8080..."
cd /home/ec2-user/medsight-interface
npm run dev &
FRONTEND_PID=$!

echo ""
echo "=========================================="
echo "MedSight is running!"
echo "Backend PID: $BACKEND_PID"
echo "Frontend PID: $FRONTEND_PID"
echo "=========================================="
echo "Frontend: http://0.0.0.0:8080"
echo "Backend: http://localhost:3001"
echo ""
echo "Press Ctrl+C to stop both servers"
echo "=========================================="

# Wait for both processes
wait
