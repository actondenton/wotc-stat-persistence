//---------------------------------------------------------------------------------------
// FILE: X2EventListener_CampaignStatArchive.uc
// PURPOSE: Listen for UnitRankUp and archive character-pool soldier base stats.
//---------------------------------------------------------------------------------------
class X2EventListener_CampaignStatArchive extends X2EventListener;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateRankUpListenerTemplate());
	return Templates;
}

static function X2EventListenerTemplate CreateRankUpListenerTemplate()
{
	local X2EventListenerTemplate Template;

	`CREATE_X2TEMPLATE(class'X2EventListenerTemplate', Template, 'CampaignStatArchive_RankUpListener');

	// Promotions happen on the Avenger / strategy layer.
	Template.RegisterInStrategy = true;
	Template.RegisterInTactical = false;

	// Vanilla AddEvent uses ELD_OnStateSubmitted — unit base stats are final.
	Template.AddEvent('UnitRankUp', OnUnitRankUp);

	return Template;
}

static function EventListenerReturn OnUnitRankUp(Object EventData, Object EventSource, XComGameState GameState, Name EventID, Object CallbackData)
{
	local XComGameState_Unit Unit;
	local XComGameStateHistory History;

	// UnitRankUp is triggered as TriggerEvent('UnitRankUp', self, , NewGameState)
	// so EventData is the unit.
	Unit = XComGameState_Unit(EventData);
	if (Unit == none)
	{
		Unit = XComGameState_Unit(EventSource);
	}

	if (Unit == none)
	{
		return ELR_NoInterrupt;
	}

	// Prefer the submitted history version so we read post-promotion base stats.
	History = `XCOMHISTORY;
	if (History != none)
	{
		Unit = XComGameState_Unit(History.GetGameStateForObjectID(Unit.ObjectID));
	}

	if (Unit != none)
	{
		class'CSA_StatExporter'.static.ArchiveSoldierIfEligible(Unit);
	}

	return ELR_NoInterrupt;
}
