--[[
	Shared type definitions for the Tycoon game.
	Used by both server and client.
]]

export type TycoonData = {
	Cash: number,
	Rebirths: number,
	RebirthMultiplier: number,
	UnlockedItems: { [string]: boolean },
	Upgrades: { [string]: number },
	GamePasses: { [string]: boolean },
}

export type PlotInfo = {
	PlotId: string,
	OwnerId: number?,
	TycoonModel: Model?,
}

export type TycoonItem = {
	Id: string,
	Name: string,
	Price: number,
	Category: string,
	Prerequisites: { string }?,
	IncomePerSecond: number?,
	IncomeMultiplier: number?,
}

export type UpgradeInfo = {
	Id: string,
	Name: string,
	BaseCost: number,
	CostMultiplier: number,
	MaxLevel: number,
	Effect: string,
	EffectPerLevel: number,
}

return nil
