//---------------------------------------------------------------------------------------
// FILE: CSA_Settings.uc
// PURPOSE: Config knobs for Campaign Stat Archive (personal use).
//---------------------------------------------------------------------------------------
class CSA_Settings extends Object config(CampaignStatArchive);

var config bool bEnabled;
var config bool bOnlyCharacterPoolSoldiers;
var config bool bIncludeClassRebuildLine;
var config bool bDebugLogging;
var config string OutputPathPrefix;

static function bool IsEnabled()
{
	return default.bEnabled;
}

static function bool OnlyCharacterPoolSoldiers()
{
	return default.bOnlyCharacterPoolSoldiers;
}

static function bool IncludeClassRebuildLine()
{
	return default.bIncludeClassRebuildLine;
}

static function bool DebugLogging()
{
	return default.bDebugLogging;
}

static function string GetOutputPathPrefix()
{
	return default.OutputPathPrefix;
}

static function LogMsg(string Message)
{
	if (default.bDebugLogging)
	{
		`log("CampaignStatArchive:" @ Message);
	}
}

defaultproperties
{
	bEnabled=true
	bOnlyCharacterPoolSoldiers=true
	bIncludeClassRebuildLine=true
	bDebugLogging=true
	OutputPathPrefix="..\\Binaries\\"
}
