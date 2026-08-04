.PHONY: build test deploy-anvil deploy-sepolia \
	show-anvil show-sepolia balance-anvil balance-sepolia role-anvil role-sepolia \
	transfer-anvil transfer-sepolia approve-anvil approve-sepolia \
	transfer-from-anvil transfer-from-sepolia


-include .env

MINTER_ROLE := $(shell cast keccak "MINTER_ROLE")
ACCOUNT_ANVIL ?= $(OWNER_ADDRESS_ANVIL)
ACCOUNT_SEPOLIA ?= $(OWNER_ADDRESS)

build:
	forge build

test:
	forge test

deploy-anvil:
	TEST_MODE=1 forge script script/DeployERC20SPD.s.sol:DeployERC20SPD \
		--rpc-url "$(RPC_URL_ANVIL)" \
		--broadcast

deploy-sepolia:
	TEST_MODE=0 forge script script/DeployERC20SPD.s.sol:DeployERC20SPD \
		--rpc-url "$(RPC_URL)" \
		--broadcast

# Read the token. Set ACCOUNT_ANVIL or ACCOUNT_SEPOLIA to query another address.
show-anvil:
	@echo "name:"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "name()(string)" --rpc-url "$(RPC_URL_ANVIL)"
	@echo "symbol:"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "symbol()(string)" --rpc-url "$(RPC_URL_ANVIL)"
	@echo "totalSupply:"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "totalSupply()(uint256)" --rpc-url "$(RPC_URL_ANVIL)"
	@echo "cap:"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "cap()(uint256)" --rpc-url "$(RPC_URL_ANVIL)"
	@echo "balanceOf($(ACCOUNT_ANVIL)):"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "balanceOf(address)(uint256)" "$(ACCOUNT_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"
	@echo "hasRole(MINTER_ROLE,$(ACCOUNT_ANVIL)):"; cast call "$(CONTRACT_ADDRESS_ANVIL)" "hasRole(bytes32,address)(bool)" "$(MINTER_ROLE)" "$(ACCOUNT_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"

show-sepolia:
	@echo "name:"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "name()(string)" --rpc-url "$(RPC_URL)"
	@echo "symbol:"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "symbol()(string)" --rpc-url "$(RPC_URL)"
	@echo "totalSupply:"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "totalSupply()(uint256)" --rpc-url "$(RPC_URL)"
	@echo "cap:"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "cap()(uint256)" --rpc-url "$(RPC_URL)"
	@echo "balanceOf($(ACCOUNT_SEPOLIA)):"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "balanceOf(address)(uint256)" "$(ACCOUNT_SEPOLIA)" --rpc-url "$(RPC_URL)"
	@echo "hasRole(MINTER_ROLE,$(ACCOUNT_SEPOLIA)):"; cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "hasRole(bytes32,address)(bool)" "$(MINTER_ROLE)" "$(ACCOUNT_SEPOLIA)" --rpc-url "$(RPC_URL)"
#----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
#----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
#these commnad require input in the shell for example: 
#make transfer-anvil AMOUNT=10 TO=0x1234567890123456789012345678901234567890 PRIVATE_KEY_ANVIL=0x1234567890123456789012345678901234567890123456789012345678901234
#----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
#----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
balance-anvil:
	cast call "$(CONTRACT_ADDRESS_ANVIL)" "balanceOf(address)(uint256)" "$(ACCOUNT_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"

balance-sepolia:
	cast call "$(CONTRACT_ADDRESS_SEPOLIA)" "balanceOf(address)(uint256)" "$(ACCOUNT_SEPOLIA)" --rpc-url "$(RPC_URL)"

# State-changing calls. AMOUNT is expressed in the token's smallest unit.
transfer-anvil:
	cast send "$(CONTRACT_ADDRESS_ANVIL)" "transfer(address,uint256)" "$(TO)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"

transfer-sepolia:
	cast send "$(CONTRACT_ADDRESS_SEPOLIA)" "transfer(address,uint256)" "$(TO)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY)" --rpc-url "$(RPC_URL)"

approve-anvil:
	cast send "$(CONTRACT_ADDRESS_ANVIL)" "approve(address,uint256)" "$(SPENDER)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"

approve-sepolia:
	cast send "$(CONTRACT_ADDRESS_SEPOLIA)" "approve(address,uint256)" "$(SPENDER)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY)" --rpc-url "$(RPC_URL)"

# The selected private key must belong to the previously approved spender.
transfer-from-anvil:
	cast send "$(CONTRACT_ADDRESS_ANVIL)" "transferFrom(address,address,uint256)" "$(FROM)" "$(TO)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY_ANVIL)" --rpc-url "$(RPC_URL_ANVIL)"

transfer-from-sepolia:
	cast send "$(CONTRACT_ADDRESS_SEPOLIA)" "transferFrom(address,address,uint256)" "$(FROM)" "$(TO)" "$(AMOUNT)" --private-key "$(PRIVATE_KEY)" --rpc-url "$(RPC_URL)"
