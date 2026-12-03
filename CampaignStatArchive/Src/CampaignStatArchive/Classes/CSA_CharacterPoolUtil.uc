//---------------------------------------------------------------------------------------
// FILE: CSA_CharacterPoolUtil.uc
// PURPOSE: Detect whether a barracks soldier matches a Character Pool entry.
//---------------------------------------------------------------------------------------
class CSA_CharacterPoolUtil extends Object;

/// Match by first + last name against the live Character Pool.
/// V1 leaves duplicate-name collisions to the player.
static function bool IsInCharacterPool(XComGameState_Unit Unit)
{
	local CharacterPoolManager PoolMgr;
	local XComGameState_Unit PoolUnit;
	local int i;
	local string FirstName, LastName;

	if (Unit == none)
	{
		return false;
	}

	PoolMgr = CharacterPoolManager(`XENGINE.GetCharacterPoolManager());
	if (PoolMgr == none)
	{
		class'CSA_Settings'.static.LogMsg("CharacterPoolManager missing; treating soldier as not in pool.");
		return false;
	}

	FirstName = Unit.GetFirstName();
	LastName = Unit.GetLastName();

	for (i = 0; i < PoolMgr.CharacterPool.Length; ++i)
	{
		PoolUnit = PoolMgr.CharacterPool[i];
		if (PoolUnit == none)
		{
			continue;
		}

		if (PoolUnit.GetFirstName() == FirstName && PoolUnit.GetLastName() == LastName)
		{
			return true;
		}
	}

	return false;
}
