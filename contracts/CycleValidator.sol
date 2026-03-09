// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IUniswapV2Pair {
    function token0() external view returns (address);
    function token1() external view returns (address);
    function getReserves()
        external
        view
        returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
}

contract CycleValidator {
    error InvalidPath();
    error InvalidPoolTokenMatch(address pool, address tokenIn, address tokenOut);
    error NotProfitable(uint256 amountIn, uint256 amountOut);
    error MinOutNotMet(uint256 minOut, uint256 amountOut);

    uint256 public constant FEE_NUMERATOR = 997;
    uint256 public constant FEE_DENOMINATOR = 1000;

    function getAmountOut(
        uint256 amountIn,
        uint256 reserveIn,
        uint256 reserveOut
    ) public pure returns (uint256) {
        require(amountIn > 0, "amountIn=0");
        require(reserveIn > 0 && reserveOut > 0, "bad reserves");

        uint256 amountInWithFee = amountIn * FEE_NUMERATOR;
        uint256 numerator = amountInWithFee * reserveOut;
        uint256 denominator = reserveIn * FEE_DENOMINATOR + amountInWithFee;

        return numerator / denominator;
    }

    function validateCycle(
        address[] calldata tokens,
        address[] calldata pools,
        uint256 amountIn,
        uint256 minOut
    ) external view returns (uint256 amountOut) {
        if (tokens.length < 2) revert InvalidPath();
        if (pools.length != tokens.length - 1) revert InvalidPath();
        if (pools.length != tokens.length - 1) revert InvalidPath();

        amountOut = amountIn;

        for (uint256 i = 0; i < pools.length; i++) {
            address tokenIn = tokens[i];
            address tokenOut = tokens[i + 1];

            IUniswapV2Pair pair = IUniswapV2Pair(pools[i]);

            address t0 = pair.token0();
            address t1 = pair.token1();

            (uint112 r0, uint112 r1, ) = pair.getReserves();

            if (tokenIn == t0 && tokenOut == t1) {
                amountOut = getAmountOut(amountOut, uint256(r0), uint256(r1));
            } else if (tokenIn == t1 && tokenOut == t0) {
                amountOut = getAmountOut(amountOut, uint256(r1), uint256(r0));
            } else {
                revert InvalidPoolTokenMatch(pools[i], tokenIn, tokenOut);
            }
        }

        if (amountOut <= amountIn) {
            revert NotProfitable(amountIn, amountOut);
        }

        if (amountOut < minOut) {
            revert MinOutNotMet(minOut, amountOut);
        }
    }
}