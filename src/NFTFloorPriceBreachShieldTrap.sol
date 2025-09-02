// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "../lib/drosera-contracts/interfaces/ITrap.sol";
import {AggregatorV3Interface} from "../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";
import {IERC721} from "../lib/forge-std/src/interfaces/IERC721.sol";

contract NFTFloorPriceBreachShieldTrap is ITrap {
    // The NFT collection to monitor
    IERC721 public immutable NFT_COLLECTION;

    // The Chainlink price feed for the NFT floor price
    AggregatorV3Interface public immutable PRICE_FEED;

    // The floor price threshold that triggers the trap.
    // The price is represented with 8 decimal places.
    uint256 public constant FLOOR_PRICE_THRESHOLD = 100 * 1e8; // 100 USD

    // The owner of the contract
    address public immutable OWNER;

    constructor() {
        NFT_COLLECTION = IERC721(0x98aaD23EdC8248D79A91009B5CE110365C2dc7A8); // MockNFT
        PRICE_FEED = AggregatorV3Interface(0x4Ec50CB353747b2585F9B4b56b53Af756D095300); // MockV3Aggregator
        OWNER = msg.sender;
    }

    function collect() external view override returns (bytes memory) {
        (, int256 price, , , ) = PRICE_FEED.latestRoundData();
        return abi.encode(price);
    }

    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length < 1) {
            return (false, "");
        }

        (int256 latestPrice) = abi.decode(data[data.length - 1], (int256));

        bool triggered = latestPrice < int256(FLOOR_PRICE_THRESHOLD);

        if (triggered) {
            bytes memory responseData = abi.encode(latestPrice, FLOOR_PRICE_THRESHOLD);
            return (true, responseData);
        }

        return (false, "");
    }
}
