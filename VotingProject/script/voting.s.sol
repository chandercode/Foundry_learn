//pragma SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {Voting} from "../src/Voting.sol";

contract VotingScript is Script{
    function run () external{
        vm.startBroadcast();
        Voting voting = new Voting();
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");
        vm.stopBroadcast();
    }
}
