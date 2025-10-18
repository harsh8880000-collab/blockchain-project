pragma solidity ^0.8.21;

/*
🗳️ Decentralized Voting Smart Contract
-------------------------------------
Features:
- Admin can add candidates & register voters.
- Only registered voters can vote once.
- Voting period controlled by admin.
- Anyone can view candidates and winner.
*/

contract Voting {
    struct Candidate {
        uint id;
        string name;
        uint voteCount;
    }

    struct Voter {
        bool isRegistered;
        bool hasVoted;
        uint voteChoiceId;
    }

    address public admin;
    uint public candidatesCount;
    bool public votingActive;

    mapping(uint => Candidate) public candidates;
    mapping(address => Voter) public voters;

    event Voted(uint indexed candidateId, address indexed voter);
    event CandidateAdded(uint indexed id, string name);
    event VoterRegistered(address indexed voter);
    event VotingStarted();
    event VotingEnded();

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call this function.");
        _;
    }

    modifier mustBeActive() {
        require(votingActive, "Voting is not active.");
        _;
    }

    modifier mustBeInactive() {
        require(!votingActive, "Voting is currently active.");
        _;
    }

    constructor() {
        admin = msg.sender;
        votingActive = false;
        // Optionally add default candidates
        addCandidate("Candidate Luna");
        addCandidate("Candidate Orion");
    }


    function addCandidate(string memory _name) public onlyAdmin mustBeInactive {
        require(bytes(_name).length > 0, "Candidate name cannot be empty.");
        candidatesCount++;
        candidates[candidatesCount] = Candidate(candidatesCount, _name, 0);
        emit CandidateAdded(candidatesCount, _name);
    }

    function registerVoter(address _voter) public onlyAdmin mustBeInactive {
        require(_voter != address(0), "Invalid voter address.");
        require(!voters[_voter].isRegistered, "Voter already registered.");
        voters[_voter].isRegistered = true;
        emit VoterRegistered(_voter);
    }

    function startVoting() public onlyAdmin mustBeInactive {
        require(candidatesCount > 0, "No candidates available.");
        votingActive = true;
        emit VotingStarted();
    }

    function endVoting() public onlyAdmin mustBeActive {
        votingActive = false;
        emit VotingEnded();
    }

    function vote(uint _candidateId) public mustBeActive {
        Voter storage sender = voters[msg.sender];

        require(sender.isRegistered, "You are not a registered voter.");
        require(!sender.hasVoted, "You have already voted.");
        require(_candidateId > 0 && _candidateId <= candidatesCount, "Invalid candidate ID.");

        sender.hasVoted = true;
        sender.voteChoiceId = _candidateId;

        candidates[_candidateId].voteCount++;

        emit Voted(_candidateId, msg.sender);
    }


    function getCandidate(uint _candidateId)
        public
        view
        returns (uint id, string memory name, uint voteCount)
    {
        require(_candidateId > 0 && _candidateId <= candidatesCount, "Invalid candidate ID.");
        Candidate memory c = candidates[_candidateId];
        return (c.id, c.name, c.voteCount);
    }

    function getWinner()
        public
        view
        mustBeInactive
        returns (string memory winnerName, uint voteCount)
    {
        uint maxVotes = 0;
        uint winnerId = 0;

        for (uint i = 1; i <= candidatesCount; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winnerId = i;
            }
        }

        if (winnerId == 0) {
            return ("No votes cast yet", 0);
        }

        Candidate memory winner = candidates[winnerId];
        return (winner.name, winner.voteCount);
    }
}
