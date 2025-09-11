// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Response {
    event FloorPriceBreached(
        int256 latestPrice,
        uint256 adjustedFloorPrice
    );

    function executeFloorPriceBreachResponse(bytes calldata data) external {
        (int256 latestPrice, uint256 adjustedFloorPrice) = abi.decode(
            data,
            (int256, uint256)
        );
        emit FloorPriceBreached(latestPrice, adjustedFloorPrice);
    }
}
