
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Counter.sol";

contract CounterTest is Test {

    Counter counter;

    // Deploy a fresh contract before every test
    function setUp() public {
        counter = new Counter();
    }

    // Test 1: Initial value
    function testInitialCount() public {
        assertEq(counter.count(), 0);
    }

    // Test 2: Increment
    function testIncrement() public {
        counter.increment();
        assertEq(counter.count(), 1);
    }

    // Test 3: Decrement
    function testDecrement() public {
        counter.increment();
        counter.increment();
        counter.decrement();

        assertEq(counter.count(), 1);
    }

    // Test 4: Cannot decrement below zero
  function testDecrementAtZero() public {
    vm.expectRevert();
    counter.decrement();
}

    // Test 5: Check owner
    function testOwner() public {
        assertEq(counter.owner(), address(this));
    }

    // Test 6: Non-owner cannot reset
    function testNonOwnerCannotReset() public {
        address user = address(0x1234);

        counter.increment();
        counter.increment();

        vm.prank(user);
        vm.expectRevert();
        counter.reset();

        assertEq(counter.count(), 2);
    }

    // Test 7: Owner can reset
    function testOwnerCanReset() public {
        counter.increment();
        counter.increment();

        counter.reset();

        assertEq(counter.count(), 0);
    }

    // Test 8: Update name
    function testSetName() public {
        counter.setName("Gold Counter");

        assertEq(counter.name(), "Gold Counter");
    }
}
