// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract gNGN{
    //State variables
    uint256 private _totalSupply;
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    mapping(address => bool) private _blacklisted;

    string private _name = "Government Naira";
    string private _symbol = "gNGN";
    uint8 private _decimals = 18;

    address private _governor;

    //Events
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );
    event Transfer(
        address indexed from,
        address indexed to,
        uint256 value
    );
    event BlacklistUpdated(
        address indexed account,
        bool blacklisted
    );

    //Constructor
    constructor() {
        _governor = msg.sender;
    }

    //Modifiers
    modifier onlyGovernor() {
        require(
            msg.sender == _governor,
            "Only Governor can perform this action"
        );
        _;
    }
    
    modifier notBlacklisted(address account) {
        require(
            !_blacklisted[account],
            "Address is Blacklisted"
        );
        _;
    }

    // ERC-20 Functions

    function totalSupply() public view returns(uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }
    function transfer(address to, uint256 amount) 
    public notBlacklisted(msg.sender) notBlacklisted(to) returns(bool) {
        require(to != address(0), "Cannot transfer to zero address");
        require(_balances[msg.sender] >= amount, "insufficient balance");
        
        _balances[msg.sender] -= amount;
        _balances[to] += amount;

        emit Transfer(msg.sender, to, amount);

        return true;
    }
    function approve(address spender, uint256 amount) public
    notBlacklisted(msg.sender)
    notBlacklisted(spender)
    returns (bool) {
        require(
            spender != address(0),
            "Cannot approve zero address"
        );
        _allowances[msg. sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        
        return true;
    }
    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }
    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) public
    notBlacklisted(msg.sender)
     notBlacklisted(from) 
     notBlacklisted(to) returns (bool) {
        require(to != address(0), "Cannot transfer to zero address");
        require(_balances[from] >= amount, "insufficient balance");
        require(
            _allowances[from][msg.sender] >= amount,
            "insufficient allowance"
        );
        _balances[from] -= amount;
        _balances[to] += amount;

        _allowances[from][msg.sender] -= amount;

        emit Transfer(from, to, amount);

        return true;
        }

        function name() public view returns (string memory) {
            return _name;
        }
        function symbol() public view returns (string memory) {
            return _symbol;
        }
        function decimals() public view returns (uint8) {
            return _decimals;
        } 

        //Token Management

        function mint(
            address to,
            uint256 amount
        ) public onlyGovernor notBlacklisted(to) {
            require(to != address(0), "Cannot mint to zero address");

            _totalSupply += amount;
            _balances[to] += amount;

            emit Transfer(address(0), to, amount);
        }
        function burn(address from, uint256 amount) public onlyGovernor {
            require(from != address(0), "Cannot burn from zero address");
            require(_balances[from] >= amount, "Insufficient balance");

            _balances[from] -= amount;
            _totalSupply -= amount;

            emit Transfer(from, address(0), amount);
        }
        function governor() public view returns (address) {
            return _governor;
        }
        function transferGovernor(address newGovernor) public onlyGovernor {
            require(newGovernor != address(0), "Invalid Governor Address");

            _governor = newGovernor;
        }
        function setBlacklist(
            address account,
            bool status
        ) public onlyGovernor{
            require(account != address(0), "Invalid address");

            _blacklisted[account] = status;

            emit BlacklistUpdated(account, status); 
        }
        function isBlacklisted(address account) public view returns(bool) {
            return _blacklisted[account];
        }

    }