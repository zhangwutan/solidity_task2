// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "@openzeppelin/contracts/access/Ownable.sol";

contract BeggingContract is Ownable {
    event Donation(address, uint);

    mapping (address => uint) accounts;
    address[] users;
    uint accountSum = 0;

    constructor() Ownable(msg.sender) {
    }

    function donate() public payable {
        uint value = msg.value;
        if (value == 0) {
            return;
        }
        address user = msg.sender;
        emit Donation(user, value);

        uint curAmount = accounts[user];
        accounts[user] = curAmount + value;
        accountSum += value;
        if (curAmount == 0) { // 新捐赠者
            users.push(user);
        }
    }

    function withdraw() public onlyOwner() {
        payable (msg.sender).transfer(address(this).balance);
        accountSum = 0;
        uint len = users.length;
        for (uint i = 0; i < len; i++) {
            accounts[users[i]] = 0; // 捐赠数清空
        }
         // 捐赠列表清空
        for (uint i = 0; i < len; i++) {
            users.pop();
        }
    }

    function getDonation(address addr) public view returns(uint) {
        return accounts[addr];
    }

    function getDonationSum() public view returns(uint) {
        return accountSum;
    }

    function getTopThreeDonation() public view returns(address[3] memory) {
        address[3] memory topThreeUsers = [address(0), address(0), address(0)];
        uint len = users.length;
        for (uint i = 0; i < len; i++) {
            if (accounts[users[i]] > accounts[topThreeUsers[0]]) {
                topThreeUsers[2] = topThreeUsers[1];
                topThreeUsers[1] = topThreeUsers[0];
                topThreeUsers[0] = users[i];
            } else if (accounts[users[i]] > accounts[topThreeUsers[1]]) {
                topThreeUsers[2] = topThreeUsers[1];
                topThreeUsers[1] = users[i];
            } else if (accounts[users[i]] > accounts[topThreeUsers[2]]) {
                topThreeUsers[2] = users[i];
            }
        }
        return topThreeUsers;
    }

}