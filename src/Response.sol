// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Response {
    event PriceDeviationCaught(
        int256 price1_t0,
        int256 price1_t1,
        int256 price2_t0,
        int256 price2_t1,
        uint256 deviation1,
        uint256 deviation2
    );

    function executeResponse(bytes calldata data) external {
        (int256 price1_t0, int256 price1_t1, int256 price2_t0, int256 price2_t1, uint256 deviation1, uint256 deviation2) = abi.decode(data, (int256, int256, int256, int256, uint256, uint256));
        emit PriceDeviationCaught(price1_t0, price1_t1, price2_t0, price2_t1, deviation1, deviation2);
    }
}
