
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Voting} from "../src/Voting.sol";

contract VotingTest is Test {
    Voting voting;

    address voter1 = address(1);
    address voter2 = address(2);

    function setUp() public {
        voting = new Voting();

        voting.addCandidate("Alice");
        voting.addCandidate("Bob");
    }

    // Test 1: Candidates should be added
    function testCandidatesAdded() public view {
        assertEq(voting.getCandidatesCount(), 2);
    }

    // Test 2: Candidate details should be correct
    function testCandidateDetails() public view {
        (uint256 id, string memory name, uint256 votes) =
            voting.candidates(0);

        assertEq(id, 0);
        assertEq(name, "Alice");
        assertEq(votes, 0);
    }

    // Test 3: User should be able to vote
    function testVote() public {
        vm.prank(voter1);
        voting.vote(0);

        (, , uint256 votes) = voting.candidates(0);

        assertEq(votes, 1);
    }

    // Test 4: User cannot vote twice
    function testCannotVoteTwice() public {
        vm.startPrank(voter1);

        voting.vote(0);

        vm.expectRevert("Already voted");
        voting.vote(1);

        vm.stopPrank();
    }

    // Test 5: Cannot vote for invalid candidate
    function testInvalidCandidate() public {
        vm.prank(voter1);

        vm.expectRevert("Invalid candidate");
        voting.vote(5);
    }

    // Test 6: Two different users can vote
    function testMultipleVoters() public {
        vm.prank(voter1);
        voting.vote(0);

        vm.prank(voter2);
        voting.vote(0);

        (, , uint256 votes) = voting.candidates(0);

        assertEq(votes, 2);
    }

    // Test 7: Empty candidate name should fail
    function testCannotAddEmptyCandidate() public {
        vm.expectRevert("Name required");
        voting.addCandidate("");
    }
}
