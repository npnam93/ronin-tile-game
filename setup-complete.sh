#!/bin/bash
set -e

echo "🚀 Setting up complete Ronin Tile Game project..."

# Create directory structure
mkdir -p contracts frontend/src/{components,contexts,hooks,pages,utils} backend/src scripts test

# Create package.json for root
cat > package.json << 'EOF'
{
  "name": "ronin-tile-game",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev:frontend": "cd frontend && npm run dev",
    "dev:backend": "cd backend && npm run dev",
    "build:frontend": "cd frontend && npm run build",
    "build:backend": "cd backend && npm run build",
    "install:all": "npm install && cd frontend && npm install && cd ../backend && npm install"
  }
}
EOF

# Create frontend package.json
cat > frontend/package.json << 'EOF'
{
  "name": "frontend",
  "private": true,
  "version": "0.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "ethers": "^6.8.1",
    "axios": "^1.6.2"
  },
  "devDependencies": {
    "@types/react": "^18.2.37",
    "@types/react-dom": "^18.2.15",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.2.2",
    "vite": "^5.0.0"
  }
}
EOF

# Create backend package.json
cat > backend/package.json << 'EOF'
{
  "name": "backend",
  "version": "1.0.0",
  "scripts": {
    "dev": "nodemon src/index.js",
    "start": "node src/index.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1",
    "socket.io": "^4.7.2"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  }
}
EOF

# Create frontend files
cat > frontend/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Ronin Tile Game</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
EOF

cat > frontend/vite.config.ts << 'EOF'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173
  }
})
EOF

cat > frontend/tsconfig.json << 'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true
  },
  "include": ["src"],
  "references": [{ "path": "./tsconfig.node.json" }]
}
EOF

cat > frontend/tsconfig.node.json << 'EOF'
{
  "compilerOptions": {
    "composite": true,
    "skipLibCheck": true,
    "module": "ESNext",
    "moduleResolution": "bundler",
    "allowSyntheticDefaultImports": true
  },
  "include": ["vite.config.ts"]
}
EOF

cat > frontend/src/main.tsx << 'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
EOF

cat > frontend/src/App.tsx << 'EOF'
import React, { useState } from 'react'

function App() {
  const [connected, setConnected] = useState(false)
  const [account, setAccount] = useState('')

  const connectWallet = async () => {
    if (typeof window.ethereum !== 'undefined') {
      try {
        const accounts = await window.ethereum.request({ 
          method: 'eth_requestAccounts' 
        })
        setAccount(accounts[0])
        setConnected(true)
      } catch (error) {
        console.error('Failed to connect wallet:', error)
      }
    } else {
      alert('Please install MetaMask or Ronin Wallet!')
    }
  }

  return (
    <div style={{ padding: '20px', fontFamily: 'Arial, sans-serif' }}>
      <h1>🎮 Ronin Tile Game</h1>
      
      {!connected ? (
        <button onClick={connectWallet} style={{
          padding: '10px 20px',
          fontSize: '16px',
          backgroundColor: '#4CAF50',
          color: 'white',
          border: 'none',
          borderRadius: '5px',
          cursor: 'pointer'
        }}>
          Connect Wallet
        </button>
      ) : (
        <div>
          <p>Connected: {account.substring(0, 6)}...{account.substring(38)}</p>
          <div style={{ marginTop: '20px' }}>
            <h2>Game Lobby</h2>
            <button style={{
              padding: '10px 20px',
              margin: '10px',
              backgroundColor: '#2196F3',
              color: 'white',
              border: 'none',
              borderRadius: '5px',
              cursor: 'pointer'
            }}>
              Create Match (Stake 10 RON)
            </button>
            <button style={{
              padding: '10px 20px',
              margin: '10px',
              backgroundColor: '#FF9800',
              color: 'white',
              border: 'none',
              borderRadius: '5px',
              cursor: 'pointer'
            }}>
              Join Match
            </button>
          </div>
        </div>
      )}
    </div>
  )
}

export default App
EOF

cat > frontend/src/index.css << 'EOF'
body {
  margin: 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen',
    'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue',
    sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

* {
  box-sizing: border-box;
}
EOF

# Create backend server
cat > backend/src/index.js << 'EOF'
const express = require('express');
const cors = require('cors');
const { Server } = require('socket.io');
const http = require('http');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "http://localhost:5173",
    methods: ["GET", "POST"]
  }
});

app.use(cors());
app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Server is running' });
});

// Socket.IO connection
io.on('connection', (socket) => {
  console.log('User connected:', socket.id);
  
  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

const PORT = process.env.PORT || 3001;
server.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
EOF

# Create Smart Contract
cat > contracts/RoninTileGame.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract RoninTileGame {
    struct Match {
        address player1;
        address player2;
        uint256 stake;
        address winner;
        bool completed;
    }
    
    mapping(uint256 => Match) public matches;
    uint256 public matchCount;
    
    event MatchCreated(uint256 matchId, address player1, uint256 stake);
    event MatchJoined(uint256 matchId, address player2);
    event MatchCompleted(uint256 matchId, address winner);
    
    function createMatch() external payable {
        require(msg.value > 0, "Stake required");
        matches[matchCount] = Match(msg.sender, address(0), msg.value, address(0), false);
        emit MatchCreated(matchCount, msg.sender, msg.value);
        matchCount++;
    }
    
    function joinMatch(uint256 matchId) external payable {
        Match storage m = matches[matchId];
        require(m.player2 == address(0), "Match already full");
        require(msg.value == m.stake, "Must match stake");
        m.player2 = msg.sender;
        emit MatchJoined(matchId, msg.sender);
    }
}
EOF

# Create .env.example
cat > .env.example << 'EOF'
# Ronin Network Configuration
RONIN_RPC_URL=https://api.roninchain.com/rpc
PRIVATE_KEY=your_private_key_here
CONTRACT_ADDRESS=

# Server Configuration
PORT=3001
EOF

# Create .gitignore
cat > .gitignore << 'EOF'
node_modules/
dist/
.env
.DS_Store
*.log
EOF

# Create README
cat > README.md << 'EOF'
# Ronin Tile Game

A blockchain-based tile matching game on the Ronin network.

## Quick Start

1. Install dependencies:
\`\`\`bash
npm run install:all
\`\`\`

2. Start the backend:
\`\`\`bash
npm run dev:backend
\`\`\`

3. Start the frontend:
\`\`\`bash
npm run dev:frontend
\`\`\`

4. Open http://localhost:5173

## Project Structure
- **/contracts** - Smart contracts
- **/frontend** - React frontend
- **/backend** - Node.js server
- **/scripts** - Deployment scripts

## Technologies
- Solidity (Smart Contracts)
- React + TypeScript (Frontend)
- Node.js + Express (Backend)
- Socket.IO (Real-time communication)
- Ethers.js (Blockchain interaction)
EOF

echo "✅ Project structure created successfully!"
echo ""
echo "📦 Installing dependencies..."
echo ""

# Install dependencies
npm install
cd frontend && npm install
cd ../backend && npm install
cd ..

echo ""
echo "✅ SETUP COMPLETE!"
echo ""
echo "To run the project:"
echo "1. Terminal 1: npm run dev:backend"
echo "2. Terminal 2: npm run dev:frontend"
echo "3. Open: http://localhost:5173"
