//---------------------------------------------------------------------------------------
// FILE: X2DownloadableContentInfo_CampaignStatArchive.uc
// PURPOSE: DLC entry point. Event listeners register via X2EventListener templates.
//---------------------------------------------------------------------------------------
class X2DownloadableContentInfo_CampaignStatArchive extends X2DownloadableContentInfo;

static event OnLoadedSavedGame()
{
	class'CSA_Settings'.static.LogMsg("Loaded into an existing save.");
}

static event InstallNewCampaign(XComGameState StartState)
{
	class'CSA_Settings'.static.LogMsg("Installed into a new campaign.");
}

static event OnLoadedSavedGameToStrategy()
{
	local string Prefix;

	Prefix = class'CSA_Settings'.static.GetOutputPathPrefix();
	if (Prefix == "")
	{
		class'CSA_Settings'.static.LogMsg("Strategy load complete. Rank-up archives write to XComGame\\Logs\\ (copy into Binaries for exec).");
	}
	else
	{
		class'CSA_Settings'.static.LogMsg("Strategy load complete. Rank-up archives use OutputPathPrefix=\"" $ Prefix $ "\" (Logs fallback if OpenFile fails).");
	}
}
