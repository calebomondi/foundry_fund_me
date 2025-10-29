-include .env

build:
	forge build

deploy:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(RPC_URL) --private-key $(PRIVATE_KEY) --broadcast -vvvv

deploy-sepolia1:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEP_RPC_URL) --account test03Key --sender 0x98A7234c06461479C657F9439B2ED46a04f3A5c4 --broadcast

deploy-sepolia2:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEP_RPC_URL) --account test03Key --sender 0x98A7234c06461479C657F9439B2ED46a04f3A5c4 --broadcast --verify --skip HelperConfig --etherscan-api-key $(ETHERSCAN_API_KEY)