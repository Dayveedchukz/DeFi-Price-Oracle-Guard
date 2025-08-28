// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {Response} from "../src/Response.sol";
import {MockNFT} from "../src/mocks/MockNFT.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract Deploy is Script {
    function run() external returns (address, address, address) {
        vm.startBroadcast();

        Response response = new Response();
        MockNFT mockNft = new MockNFT();
        MockV3Aggregator mockAggregator = new MockV3Aggregator(2000 * 1e8);

        vm.stopBroadcast();

        return (address(response), address(mockNft), address(mockAggregator));
    }
}
