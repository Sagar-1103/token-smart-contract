// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Token {
    
    // Token details
    string public name;                         
    string public symbol;                 
    uint8 public decimals;               
    uint256 public totalSupply;              
    address public owner;            
    
    // Storing token balances for every address
    mapping(address => uint256) public balanceOf;
    
    // Storing allowances for token transfers on behalf of other addresses
    mapping(address => mapping(address => uint256)) public allowance;
    
    // Events to let the world know what happened
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Mint(address indexed to, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    // Modifier to restrict access to owner for specific actions
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the contract owner can call this function");
        _;
    }
    

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        require(bytes(_name).length > 0, "Token name cannot be empty");
        require(bytes(_symbol).length > 0, "Token symbol cannot be empty");
        require(_decimals <= 18, "Decimals cannot exceed 18");
        
        name = _name;      
        symbol = _symbol;
        decimals = _decimals;
        owner = msg.sender;
        
        emit OwnershipTransferred(address(0), owner);
    }
    
    // Owner can mint new tokens and give them to someone
    function mint(address to, uint256 amount) public onlyOwner {
        require(to != address(0), "Cannot mint tokens to zero address");
        require(amount > 0, "Mint amount must be greater than zero");
        
        totalSupply += amount;
        balanceOf[to] += amount;
        
        emit Mint(to, amount);
        emit Transfer(address(0), to, amount);
    }
    
    // Send tokens from me to someone else
    function transfer(address to, uint256 amount) public returns (bool success) {
        require(to != address(0), "Cannot transfer to zero address");
        require(amount > 0, "Transfer amount must be greater than zero");
        require(balanceOf[msg.sender] >= amount, "Insufficient balance for transfer");
        
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        
        emit Transfer(msg.sender, to, amount);
        return true;
    }
    
    // Send tokens on behalf of someone else (will need approval first)
    function transferFrom(address from, address to, uint256 amount) public returns (bool success) {
        require(from != address(0), "Cannot transfer from zero address");
        require(to != address(0), "Cannot transfer to zero address");
        require(amount > 0, "Transfer amount must be greater than zero");
        require(balanceOf[from] >= amount, "Insufficient balance in source account");
        require(allowance[from][msg.sender] >= amount, "Insufficient allowance for this transfer");
        
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        allowance[from][msg.sender] -= amount;
        
        emit Transfer(from, to, amount);
        return true;
    }
    
    // Give someone permission to spend your tokens
    function approve(address spender, uint256 amount) public returns (bool success) {
        require(spender != address(0), "Cannot approve zero address as spender");
        
        allowance[msg.sender][spender] = amount;
        return true;
    }
    
    // Change the owner of the contract
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "New owner cannot be zero address");
        
        address previousOwner = owner;
        owner = newOwner;
        
        emit OwnershipTransferred(previousOwner, newOwner);
    }
    
    // Check anyones balance
    function getBalance(address account) public view returns (uint256 balance) {
        return balanceOf[account];
    }
}