// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;


contract SepoliaEtherWallet {
    // ---------- Storage ----------
    mapping(address => uint256) private balances;

    // Reentrancy guard
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;
    uint256 private status;

    // ---------- Events ----------
    event Deposited(address indexed from, uint256 amount);
    event Withdrawn(address indexed to, uint256 amount);
    event Sent(address indexed from, address indexed to, uint256 amount);
    event SentWithData(address indexed from, address indexed to, uint256 amount, bytes data);

    // ---------- Constructor ----------
    constructor() {
        status = NOT_ENTERED;
    }

    // ---------- Modifiers ----------
    modifier nonReentrant() {
        require(status == NOT_ENTERED, "Reentrant call");
        status = ENTERED;
        _;
        status = NOT_ENTERED;
    }

    // ---------- Deposit functions ----------
    /// @notice Deposit Ether into the contract and credit msg.sender's internal balance
    function deposit() external payable {
        require(msg.value > 0, "Must send > 0");
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    /// @notice Allow plain transfers (receive) to credit sender's internal balance
    receive() external payable {
        require(msg.value > 0, "Must send > 0");
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    /// @notice Fallback also credits (defensive)
    fallback() external payable {
        require(msg.value > 0, "Must send > 0");
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    // ---------- View functions ----------
    /// @notice Get internal balance of any address
    function balanceOf(address who) external view returns (uint256) {
        return balances[who];
    }

    // ---------- Withdraw / Send functions ----------
    /// @notice Withdraw ETH from your internal balance back to your address (EOA or contract)
    /// @dev Only msg.sender may withdraw their own balance.
    function withdraw(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be > 0");
        uint256 bal = balances[msg.sender];
        require(bal >= amount, "Insufficient balance");

        // Effects
        balances[msg.sender] = bal - amount;

        // Interaction
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "Withdraw transfer failed");

        emit Withdrawn(msg.sender, amount);
    }

    /// @notice Send ETH from msg.sender's internal balance to any recipient (EOA or contract) without data
    /// @dev Only msg.sender can initiate and subtract from their balance.
    function sendTo(address payable to, uint256 amount) external nonReentrant {
        require(to != address(0), "Invalid recipient");
        require(amount > 0, "Amount must be > 0");

        uint256 bal = balances[msg.sender];
        require(bal >= amount, "Insufficient balance");

        // Effects
        balances[msg.sender] = bal - amount;

        // Interaction
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "Transfer failed");

        emit Sent(msg.sender, to, amount);
    }

    /// @notice Send ETH with calldata to a contract recipient (for calls that expect data)
    /// @dev The recipient contract's fallback / payable function will be invoked with provided data.
    function sendToContract(address to, uint256 amount, bytes calldata data) external nonReentrant {
        require(to != address(0), "Invalid recipient");
        require(amount > 0, "Amount must be > 0");

        uint256 bal = balances[msg.sender];
        require(bal >= amount, "Insufficient balance");

        // Effects
        balances[msg.sender] = bal - amount;

        // Interaction: call with provided calldata
        (bool ok, ) = to.call{value: amount}(data);
        require(ok, "Contract call failed");

        emit SentWithData(msg.sender, to, amount, data);
    }

  
    /// @notice Emergency view: total ETH held by this contract (sum of all internal balances)
    function totalHeld() external view returns (uint256) {
        return address(this).balance;
    }
}
