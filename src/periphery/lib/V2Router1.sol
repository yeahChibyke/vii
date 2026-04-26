// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IV2Factory} from "../../core/interfaces/IV2Factory.sol";
import {IV2Router1} from "./interfaces/IV2Router1.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IWETH} from "./interfaces/IWETH.sol";
import {V2Library} from "./V2Library.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

// contract V2Router1 is IV2Router1 {
//     using SafeERC20 for IERC20;

//     address public immutable override factory;
//     address public immutable override WETH;

//     modifier ensure(uint256 deadline) {
//         require(deadline >= block.timestamp, "V2Router1: EXPIRED");
//         _;
//     }

//     constructor(address _factory, address _WETH) {
//         factory = _factory;
//         WETH = _WETH;
//     }

//     receive() external payable {
//         assert(msg.sender == WETH); // only accept ETH via fallback from the WETH contract
//     }

//     // ------------------------------------------------------------------
//     //                          ADD LIQUIDITY
//     // ------------------------------------------------------------------

//     function _addLiquidity(
//         address tokenA,
//         address tokenB,
//         uint256 amountADesired,
//         uint256 amountBDesired,
//         uint256 amountAMin,
//         uint256 amountBMin
//     ) private returns (uint256 amountA, uint256 amountB) {
//         // create the pair if it doesn't exist yet
//         if (IV2Factory(factory).getPair(tokenA, tokenB) == address(0)) {
//             IV2Factory(factory).createPair(tokenA, tokenB);
//         }
//         (uint256 reserveA, uint256 reserveB) = V2Library.getReserves(factory, tokenA, tokenB);
//         if (reserveA == 0 && reserveB == 0) {
//             (amountA, amountB) = (amountADesired, amountBDesired);
//         } else {
//             uint256 amountBOptimal = V2Library.quote(amountADesired, reserveA, reserveB);
//             if (amountBOptimal <= amountBDesired) {
//                 require(amountBOptimal >= amountBMin, "V2Router1: INSUFFICIENT_B_AMOUNT");
//                 (amountA, amountB) = (amountADesired, amountBOptimal);
//             } else {
//                 uint256 amountAOptimal = V2Library.quote(amountBDesired, reserveB, reserveA);
//                 assert(amountAOptimal <= amountADesired);
//                 require(amountAOptimal >= amountAMin, "V2Router1: INSUFFICIENT_A_AMOUNT");
//                 (amountA, amountB) = (amountAOptimal, amountBDesired);
//             }
//         }
//     }

//     function addLiquidity(
//         address tokenA,
//         address tokenB,
//         uint256 amountADesired,
//         uint256 amountBDesired,
//         uint256 amountAMin,
//         uint256 amountBMin,
//         address to,
//         uint256 deadline
//     ) external override ensure(deadline) returns (uint256 amountA, uint256 amountB, uint256 liquidity) {
//         (amountA, amountB) = _addLiquidity(tokenA, tokenB, amountADesired, amountBDesired, amountAMin, amountBMin);
//         address pair = V2Library.pairFor(factory, tokenA, tokenB);
//         tokenA.safeTransferFrom(msg.sender, pair, amountA);
//         tokenB.safeTransferFrom(msg.sender, pair, amountB);
//         liquidity = IV2Pair(pair).mint(to);
//     }

//     function addLiquidityETH(
//         address token,
//         uint256 amountTokenDesired,
//         uint256 amountTokenMin,
//         uint256 amountETHMin,
//         address to,
//         uint256 deadline
//     ) external payable override ensure(deadline) returns (uint256 amountToken, uint256 amountETH, uint256 liquidity) {
//         (amountToken, amountETH) =
//             _addLiquidity(token, WETH, amountTokenDesired, msg.value, amountTokenMin, amountETHMin);
//         address pair = V2Library.pairFor(factory, token, WETH);
//         token.safeTransferFrom(msg.sender, pair, amountToken);
//         IWETH(WETH).deposit{value: amountETH}();
//         assert(IWETH(WETH).transfer(pair, amountETH));
//         liquidity = IV2Pair(pair).mint(to);
//         if (msg.value > amountETH) _safeTransferETH(msg.sender, msg.value - amountETH); // refund dust eth, if any
//     }

//     // ------------------------------------------------------------------
//     //                         REMOVE LIQUIDITY
//     // ------------------------------------------------------------------
// }
