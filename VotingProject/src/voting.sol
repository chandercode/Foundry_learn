//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Voting{
    struct Candidate{
        uint id;
        string name;
        uint voteCount;
    }
    Candidate[] public candidates;

    mapping(address => bool) public hasVoted;

   event CandidateAdded(uint256 candidateId, string name);
   event VoteCast(address voter, uint256 candidateId);

   function addCandidate(string memory _name)public{
    require(bytes(_name).length > 0, "Candidate name cannot be empty");
    candidates.push(
        Candidate({
            id: candidates.length,
            name: _name,
            voteCount: 0
        })
    );
    emit CandidateAdded(candidates.length - 1, _name);
   }
   function vote(uint256 _candidateId)public{
    require(!hasVoted[msg.sender], "You have already voted");
    require(_candidateId < candidates.length, "Invalid candidate ID");

    hasVoted[msg.sender] = true;
    candidates[_candidateId].voteCount++;

    emit VoteCast(msg.sender, _candidateId);
   }

}