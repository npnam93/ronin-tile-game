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
