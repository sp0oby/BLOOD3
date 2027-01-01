// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract Zoo {
    struct Point { int128 x; uint64 y; }
    struct Order { address maker; Point[] path; string memo; bytes4 tag; }
    enum Mood { Calm, Wild }
    event Placed(address indexed who, uint256 indexed id, string memo, Order order);
    event Named(string indexed name, bool ok);
    error TooWild(Mood mood, uint256 limit);
    error Nope();
    error Words(string why, Point at);
    mapping(uint256 => uint256) public paid;
    string public motto;
    address public keeper;
    constructor(Order memory first, uint64[] memory nums, address to) { motto = first.memo; keeper = to; paid[0] = nums.length; }
    function echo(Order calldata o) external pure returns (Order memory) { return o; }
    function echoMany(Order[] calldata o, uint8[3] calldata tiny) external pure returns (Order[] memory orders, uint8[3] memory small) { return (o, tiny); }
    function numbers(int256 a, int8 b, uint128 c, bool d, bytes32 e, bytes calldata f) external pure returns (int256, int8, uint128, bool, bytes32, bytes memory) { return (a, b, c, d, e, f); }
    function grid(uint256[][2] calldata g) external pure returns (uint256[][2] memory) { return g; }
    function names(string[] calldata s) external pure returns (string[] memory) { return s; }
    function pair(uint256 a) external pure returns (uint256) { return a; }
    function pair(uint256 a, address b) external pure returns (uint256 sum, address) { return (a + 1, b); }
    function place(Order calldata o, uint256 id) external payable { paid[id] = msg.value; emit Placed(msg.sender, id, o.memo, o); emit Named(o.memo, true); }
    function fail(uint256 n) external pure { if (n == 0) revert Nope(); if (n == 1) revert TooWild(Mood.Wild, 7); revert Words(unicode"no é", Point(-5, 9)); }
}
