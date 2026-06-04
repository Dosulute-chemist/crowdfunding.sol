
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract crowdfunding {
    struct campaign{
        address creator;
        uint goal;
        uint deadline;
        uint amount;
        uint id;
        bool claimed;
    }
    event campaignCreated(
        uint campaignId,
        address creator,
        uint goal,
        uint deadline
    );
    event contributionMade(
        uint campaignId,
        address contributor,
        uint amount
    );
    event fundsWithdrawn(
        uint campaignId,
        address creator,
        uint amount
    );
    event RefundClaimed(
        uint campaignId,
        address creator,
        uint amount
    );

    //so am using this to store all campaigns
    uint public campaignCount;
    uint public totalCampaigns;
    mapping(uint => campaign) public campaigns;
    mapping(uint => mapping(address => uint))public contributions;
        
    function createCampaign(uint _goal, uint _deadline) public{
        campaignCount++;

        campaigns[campaignCount] = campaign(
            msg.sender,
            _goal,
            block.timestamp + _deadline,
            0,
            campaignCount,
            false
        );
        
        
    }
    //this is to create contribution and to store the amount of people that contributed
function contribute(uint _campaignId) public payable {
    campaign storage _campaign = campaigns[_campaignId];
    require(block.timestamp < _campaign.deadline, "campaign ended");
    require(msg.value > 0, "send ETH");
    _campaign.amount += msg.value; // Also fixed: `amountRaised` → `amount` to match struct
    contributions[_campaignId][msg.sender] += msg.value;
}
function refund(uint _campaignId) public{
    campaign storage _campaign = campaigns[_campaignId];
    require(block.timestamp > _campaign.deadline, "still running");
    require(_campaign.amount < _campaign.goal, "campaign reached goal");
    
    
    uint amount = contributions[_campaignId][msg.sender];
    require(
        amount > 0,
        "no contribution"
    );
    contributions[_campaignId][msg.sender] = 0;
    (bool success, ) = msg.sender.call{value: amount}("");
require(success, "Transfer failed");
    }
    //this funnction is used for reentrancy gaurd
    function withdraw(uint _campaignId)
    public 
    
    {
        campaign storage _campaign = campaigns[_campaignId];
        require(
            msg.sender == _campaign.creator,"Not sender"
        );
        require(
            block.timestamp >= _campaign.deadline,
            "still running"
        );
        require(
            _campaign.amountRaised >= _campaign.goal,
            "Goal not reached"
        );
        require(
            !campaign.claimed,
            "Already claimed"
        );
        campaign.claimed = true;
        payable(_campaign.creator).transfer(
            campaign.amountRaised
        );

    }

}