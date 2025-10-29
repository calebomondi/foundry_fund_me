// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe fundMe) {
        // before broadcast -> not sent as real tx just a simulation
        HelperConfig helperConfig = new HelperConfig();
        (address ETHUSDPriceFeed) = helperConfig.activeNetworkConfig();

        // after broadcast -> sent as a real tx
        vm.startBroadcast();
        fundMe = new FundMe(ETHUSDPriceFeed);
        vm.stopBroadcast();
    }
}