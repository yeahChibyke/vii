// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IV2Pair} from "./interfaces/IV2Pair.sol";
import {Modern112} from "./lib/Modern112.sol";

contract V2OracleGetter {
    using Modern112 for uint112;
    using Modern112 for uint224;

    uint256 public constant PERIOD = 1 hours;
    uint256 public constant MAX_STALENESS = 3 hours;

    IV2Pair public immutable pair;
    address public immutable token0;
    address public immutable token1;

    uint256 public price0CumulativeLast;
    uint256 public price1CumulativeLast;
    uint32 public blockTimestampLast;

    // UQ112.112 average prices
    uint224 public price0Average;
    uint224 public price1Average;

    constructor(address _pair) {
        IV2Pair _pairContract = IV2Pair(_pair);
        pair = _pairContract;
        token0 = _pairContract.token0();
        token1 = _pairContract.token1();

        price0CumulativeLast = _pairContract.price0CumulativeLast();
        price1CumulativeLast = _pairContract.price1CumulativeLast();
        (,, blockTimestampLast) = _pairContract.getReserves();
    }

    function update() external {
        (uint256 price0Cumulative, uint256 price1Cumulative, uint32 blockTimestamp) = currentCumulativePrices();

        unchecked {
            uint32 timeElapsed = blockTimestamp - blockTimestampLast;
            require(timeElapsed >= PERIOD, "V2Oracle: PERIOD_NOT_ELAPSED");

            // overflow is desired — cumulative prices use overflow arithmetic
            price0Average = uint224((price0Cumulative - price0CumulativeLast) / timeElapsed);
            price1Average = uint224((price1Cumulative - price1CumulativeLast) / timeElapsed);
        }

        price0CumulativeLast = price0Cumulative;
        price1CumulativeLast = price1Cumulative;
        blockTimestampLast = blockTimestamp;
    }

    /// @notice Returns the TWAP-derived amount out for a given token and amount in.
    /// @dev Reverts if the oracle has never been updated or if the price is stale.
    function consult(address token, uint256 amountIn) external view returns (uint256 amountOut) {
        unchecked {
            require(uint32(block.timestamp % 2 ** 32) - blockTimestampLast < MAX_STALENESS, "V2Oracle: STALE");
        }

        if (token == token0) {
            // price0Average is token1/token0 in UQ112.112
            amountOut = (uint256(price0Average) * amountIn) >> 112;
        } else {
            require(token == token1, "V2Oracle: INVALID_TOKEN");
            // price1Average is token0/token1 in UQ112.112
            amountOut = (uint256(price1Average) * amountIn) >> 112;
        }
    }

    /// @dev Computes the current cumulative prices, accounting for time elapsed
    ///      since the pair's last update in the current block.
    function currentCumulativePrices()
        public
        view
        returns (uint256 price0Cumulative, uint256 price1Cumulative, uint32 blockTimestamp)
    {
        blockTimestamp = uint32(block.timestamp % 2 ** 32);
        price0Cumulative = pair.price0CumulativeLast();
        price1Cumulative = pair.price1CumulativeLast();

        // If the pair hasn't been interacted with this block, extend the
        // cumulative prices using the current reserves.
        (uint112 reserve0, uint112 reserve1, uint32 pairTimestampLast) = pair.getReserves();
        if (pairTimestampLast != blockTimestamp) {
            unchecked {
                uint32 timeElapsed = blockTimestamp - pairTimestampLast;
                // Will not overflow — same arithmetic the pair uses.
                price0Cumulative += uint256(reserve1.encode().uqdiv(reserve0)) * timeElapsed;
                price1Cumulative += uint256(reserve0.encode().uqdiv(reserve1)) * timeElapsed;
            }
        }
    }
}
