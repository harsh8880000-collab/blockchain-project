const Voting = artifacts.require("Voting");

module.exports = async function (deployer, network, accounts) 
{
  await deployer.deploy(Voting);
  const votingInstance = await Voting.deployed();
  console.log("✅ Voting contract deployed at address:", votingInstance.address);
};
