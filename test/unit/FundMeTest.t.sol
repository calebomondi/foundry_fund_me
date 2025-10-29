// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user"); // create a fake user address to send all tx

    uint constant SEND_VALUE = 1 ether;

    function setUp() external {
        // call script to deploy FundMe contract 
        DeployFundMe deployer = new DeployFundMe();
        fundMe = deployer.run();
        // recharge USER with 10 ether
        vm.deal(USER, 10 ether);
    }

    function testGetMinimumUSDasFive() public view {
        console.log("Minimum USD:",fundMe.MINIMUM_USD());
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        console.log("Owner is FundMeTest Contract:", fundMe.getOwner());
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        console.log("Price Feed Version:", fundMe.getVersion());
        assertEq(fundMe.getVersion(), 4);
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert(); // next call should revert
        fundMe.fund(); // send no ETH
    }

    modifier funded() {
        vm.prank(USER); // next tx will be sent by USER
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testFundUpdatesFundedDataStructure() public funded {
        // check amount funded data structure
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);

        // Check funders list
        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert(); // next call should revert
        fundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public funded {
        // Arrange
        uint256 startingFundMeBalance = address(fundMe).balance; // should be SEND_VALUE
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // should be initial balance of owner

        // Act
        vm.prank(fundMe.getOwner()); // next tx will be sent by owner
        fundMe.withdraw();

        // Assert
        uint256 endingFundMeBalance = address(fundMe).balance; // should be 0, all funds withdrawn & sent to owner
        uint256 endingOwnerBalance = fundMe.getOwner().balance;

        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        for (uint160 i = 1; i <= numberOfFunders; i++) {
            // prank as different users and fund the contract
            hoax(address(i), 10 ether); // next tx will be sent by address(i) with 10 ether balance
            fundMe.fund{value: SEND_VALUE}();
        }

        uint startingFundMeBalance = address(fundMe).balance; // should be SEND_VALUE
        uint startingOwnerBalance = fundMe.getOwner().balance; // should be initial balance of owner

        // Act
        vm.startPrank(fundMe.getOwner()); // next tx will be sent by owner
        fundMe.withdraw();
        vm.stopPrank();

        // Assert
        uint256 endingFundMeBalance = address(fundMe).balance; // should be 0, all funds withdrawn & sent to owner
        uint256 endingOwnerBalance = fundMe.getOwner().balance;

        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }
}