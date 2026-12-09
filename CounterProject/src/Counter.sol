
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Counter {
    uint256 public count;
    address public owner;
    string public name;

    constructor() {
        owner = msg.sender;
        count = 0;
        name = "My Counter";
    }

    function increment() public {
        count++;
    }

    function decrement() public {
        require(count > 0, "Counter cannot go below zero");
        count--;
    }

    function reset() public {
        require(msg.sender == owner, "Only owner can reset");
        count = 0;
    }

    function setName(string memory _name) public {
        name = _name;
    }
}
