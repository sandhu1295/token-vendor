pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    /////////////////
    /// Errors //////
    /////////////////

    // Errors go here...
    error InvalidEthAmount();
    error InvalidTokenAmount();

    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);

  
error InsufficientVendorEthBalance(
    uint256 available,
    uint256 required
);

    //////////////////////
    /// State Variables //
    //////////////////////

    YourToken public immutable yourToken;

    uint256 public constant tokensPerEth = 100;

    ////////////////
    /// Events /////
    ////////////////

    // Events go here...
    event BuyTokens(
        address indexed buyer,
        uint256 amountOfETH,
        uint256 amountOfTokens
    );

event SellTokens(
    address indexed seller,
    uint256 amountOfTokens,
    uint256 amountOfETH
);
    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function buyTokens() external payable {
        if (msg.value == 0) {
            revert InvalidEthAmount();
        }
uint256 amountToBuy = (msg.value * tokensPerEth);
        if (yourToken.balanceOf(address(this)) < amountToBuy) {
            revert InsufficientVendorTokenBalance(
                yourToken.balanceOf(address(this)),
                amountToBuy
            );
        }

        yourToken.transfer(msg.sender, amountToBuy);

        emit BuyTokens(msg.sender, msg.value, amountToBuy);
    }

    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;

    (bool success, ) = owner().call{value: amount}("");

    if (!success) {
        revert EthTransferFailed(owner(), amount);
    }
    }

    function sellTokens(uint256 amount) public {
         if (amount == 0) {
        revert InvalidTokenAmount();
    }
yourToken.transferFrom(
    msg.sender,
    address(this),
    amount
);

uint256 amountOfETHToTransfer = amount / tokensPerEth;
if (address(this).balance < amountOfETHToTransfer) {
    revert InsufficientVendorEthBalance(
        address(this).balance,
        amountOfETHToTransfer
    );
}
(bool success, ) = payable(msg.sender).call{value: amountOfETHToTransfer}("");

if (!success) {
    revert EthTransferFailed(msg.sender, amountOfETHToTransfer);
}

emit SellTokens(
    msg.sender,
    amount,
    amountOfETHToTransfer
);
    }
}