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
	class'CSA_Settings'.static.LogMsg("Strategy load complete. Rank-up archiving is active for character-pool soldiers.");
}
