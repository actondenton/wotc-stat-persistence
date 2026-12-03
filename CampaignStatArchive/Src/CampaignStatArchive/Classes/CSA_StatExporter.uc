//---------------------------------------------------------------------------------------
// FILE: CSA_StatExporter.uc
// PURPOSE: Build and write exec-compatible soldier stat scripts from base stats.
//---------------------------------------------------------------------------------------
class CSA_StatExporter extends Object
	dependson(XGTacticalGameCoreNativeBase);

/// Sanitize a soldier name into a filesystem-safe First_Last stem.
static function string BuildFileStem(XComGameState_Unit Unit)
{
	local string Stem;

	if (Unit == none)
	{
		return "Unknown_Soldier";
	}

	Stem = Unit.GetFirstName();
	if (Unit.GetLastName() != "")
	{
		if (Stem != "")
		{
			Stem $= "_";
		}
		Stem $= Unit.GetLastName();
	}

	if (Stem == "")
	{
		Stem = "Unknown_Soldier";
	}

	return SanitizeFileStem(Stem);
}

/// Replace characters that break filenames or `exec`, collapse junk to underscore.
static function string SanitizeFileStem(string Raw)
{
	local string Result;
	local int i;
	local string Ch;
	local bool bLastWasUnderscore;

	Result = "";
	bLastWasUnderscore = false;

	for (i = 0; i < Len(Raw); ++i)
	{
		Ch = Mid(Raw, i, 1);

		if (IsSafeFileChar(Ch))
		{
			Result $= Ch;
			bLastWasUnderscore = false;
		}
		else if (!bLastWasUnderscore)
		{
			Result $= "_";
			bLastWasUnderscore = true;
		}
	}

	while (Left(Result, 1) == "_")
	{
		Result = Mid(Result, 1);
	}
	while (Right(Result, 1) == "_")
	{
		Result = Left(Result, Len(Result) - 1);
	}

	if (Result == "")
	{
		Result = "Unknown_Soldier";
	}

	return Result;
}

static function bool IsSafeFileChar(string Ch)
{
	if (Ch >= "0" && Ch <= "9")
	{
		return true;
	}
	if (Ch >= "A" && Ch <= "Z")
	{
		return true;
	}
	if (Ch >= "a" && Ch <= "z")
	{
		return true;
	}
	if (Ch == "-")
	{
		return true;
	}

	return false;
}

/// Full display name quoted for setsoldierstat (handles spaces / apostrophes).
static function string BuildQuotedSoldierName(XComGameState_Unit Unit)
{
	local string FullName;

	FullName = Unit.GetFirstName();
	if (Unit.GetLastName() != "")
	{
		if (FullName != "")
		{
			FullName $= " ";
		}
		FullName $= Unit.GetLastName();
	}

	if (FullName == "")
	{
		FullName = "Unknown";
	}

	return "\"" $ FullName $ "\"";
}

static function string BuildSetSoldierStatLine(name StatName, int Value, string QuotedName)
{
	return "setsoldierstat" @ string(StatName) @ string(Value) @ QuotedName @ "1";
}

static function string BuildClassRebuildLine(XComGameState_Unit Unit)
{
	local name ClassName;
	local int Rank;

	ClassName = Unit.GetSoldierClassTemplateName();
	Rank = Unit.GetRank();

	if (ClassName == '' || ClassName == 'None' || ClassName == 'Rookie')
	{
		return "";
	}

	return "rebuildselectedsoldiersclass" @ string(ClassName) @ string(Rank);
}

static function WriteStatLine(FileWriter Writer, ECharStatType StatType, name StatConsoleName, XComGameState_Unit Unit, string QuotedName)
{
	Writer.Logf(BuildSetSoldierStatLine(StatConsoleName, int(Unit.GetBaseStat(StatType)), QuotedName));
}

/// Write / overwrite the soldier's exec script. Returns true on success.
static function bool WriteSoldierScript(XComGameState_Unit Unit)
{
	local FileWriter Writer;
	local string FileStem;
	local string OpenName;
	local string QuotedName;
	local string ClassLine;

	if (Unit == none)
	{
		return false;
	}

	FileStem = BuildFileStem(Unit);
	OpenName = class'CSA_Settings'.static.GetOutputPathPrefix() $ FileStem;
	QuotedName = BuildQuotedSoldierName(Unit);

	// FileWriter is an Actor — must Spawn, not new.
	if (`XWORLDINFO == none)
	{
		class'CSA_Settings'.static.LogMsg("No WorldInfo; cannot Spawn FileWriter for" @ FileStem);
		return false;
	}

	Writer = `XWORLDINFO.Spawn(class'FileWriter');
	if (Writer == none)
	{
		class'CSA_Settings'.static.LogMsg("Failed to Spawn FileWriter for" @ FileStem);
		return false;
	}

	// Open under Logs, then relative-prefix into Binaries. Overwrite existing file.
	if (!Writer.OpenFile(OpenName, FWFT_Log, "txt", false, false))
	{
		class'CSA_Settings'.static.LogMsg("OpenFile failed for" @ OpenName $ ".txt - check OutputPathPrefix in XComCampaignStatArchive.ini");
		Writer.Destroy();
		return false;
	}

	WriteStatLine(Writer, eStat_HP, 'eStat_HP', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Mobility, 'eStat_Mobility', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Offense, 'eStat_Offense', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Will, 'eStat_Will', Unit, QuotedName);
	WriteStatLine(Writer, eStat_ArmorMitigation, 'eStat_ArmorMitigation', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Dodge, 'eStat_Dodge', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Hacking, 'eStat_Hacking', Unit, QuotedName);
	Writer.Logf("");
	WriteStatLine(Writer, eStat_PsiOffense, 'eStat_PsiOffense', Unit, QuotedName);
	WriteStatLine(Writer, eStat_CritChance, 'eStat_CritChance', Unit, QuotedName);
	WriteStatLine(Writer, eStat_Defense, 'eStat_Defense', Unit, QuotedName);

	if (class'CSA_Settings'.static.IncludeClassRebuildLine())
	{
		ClassLine = BuildClassRebuildLine(Unit);
		if (ClassLine != "")
		{
			Writer.Logf("");
			Writer.Logf(ClassLine);
		}
	}

	Writer.CloseFile();
	Writer.Destroy();
	class'CSA_Settings'.static.LogMsg("Wrote exec script for" @ QuotedName @ "->" @ OpenName $ ".txt");
	return true;
}

/// Rank-up entry point: filter + write.
static function ArchiveSoldierIfEligible(XComGameState_Unit Unit)
{
	if (!class'CSA_Settings'.static.IsEnabled())
	{
		return;
	}

	if (Unit == none || !Unit.IsSoldier())
	{
		return;
	}

	if (class'CSA_Settings'.static.OnlyCharacterPoolSoldiers() && !class'CSA_CharacterPoolUtil'.static.IsInCharacterPool(Unit))
	{
		class'CSA_Settings'.static.LogMsg("Skipping non-pool soldier" @ BuildQuotedSoldierName(Unit));
		return;
	}

	WriteSoldierScript(Unit);
}
