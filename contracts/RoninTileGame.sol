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
