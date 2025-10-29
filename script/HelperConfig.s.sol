// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    // Config for different networks
    struct NetworkConfig {
        address priceFeed; // ETH/USD price feed address
    }

    // active network configuration
    NetworkConfig public activeNetworkConfig;

    address public constant BASE_SEPOLIA_PRICE_FEED = 0xd30e2101a97dcbAeBCBC04F14C3f624E67A35165;
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_ANSWER = 2000e8;
    uint32 public constant BASE_SEP_ID = 84532;
    uint32 public constant SEPOLIA_ID = 11155111;

    constructor() {
        if(block.chainid == SEPOLIA_ID) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else if (block.chainid == BASE_SEP_ID) {
            activeNetworkConfig = getBaseSepoliaEthConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    // get sepolia eth config
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({priceFeed: address(0)});
    }

    // get base sepolia eth config
    function getBaseSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({priceFeed: BASE_SEPOLIA_PRICE_FEED});
    }

    // get anvil eth config
    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        if(activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        // deploy mock price feed
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_ANSWER);
        vm.stopBroadcast();

        return NetworkConfig({priceFeed: address(mockPriceFeed)});
    }
}