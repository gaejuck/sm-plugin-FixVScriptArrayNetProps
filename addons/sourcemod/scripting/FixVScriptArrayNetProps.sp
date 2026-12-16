#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sourcescramble>

#define PLUGIN_VERSION "1.0.1-sm1.12"
#define GAMEDATA_FILE  "FixVScriptArrayNetProps.games"

public Plugin myinfo =
{
	name = "FixVScriptArrayNetProps",
	author = "Rushaway",
	description = "Restores VScript NetProps access to array send props (m_hMyWeapons, m_iAmmo...) on TF2 (SM 1.12 + SourceScramble)",
	version = PLUGIN_VERSION,
	url = "https://github.com/srcdslab/sm-plugin-FixVScriptArrayNetProps"
};

ArrayList g_hPatches;

public void OnPluginStart()
{
	GameData gd = new GameData(GAMEDATA_FILE);
	if (gd == null)
		SetFailState("Could not load gamedata \"%s\"", GAMEDATA_FILE);

	g_hPatches = new ArrayList();

	ApplyPatch(gd, "IsSendPropDirectlyAddressable", "IsSendPropDirectlyAddressable", true);
	ApplyPatch(gd, "IsSendPropDirectlyAddressable_ArrayTail", "IsSendPropDirectlyAddressable", false);
	ApplyPatch(gd, "IsSendPropDirectlyAddressable_InlinedSearch", "IsSendPropDirectlyAddressable_InlinedSearch", false);
	ApplyPatch(gd, "IsSendPropDirectlyAddressable_InlinedCollect", "IsSendPropDirectlyAddressable_InlinedCollect", false);
	ApplyPatch(gd, "IsSendPropDirectlyAddressable_InlinedCollect2", "IsSendPropDirectlyAddressable_InlinedCollect2", false);

	delete gd;

	LogMessage("Enabled %d memory patch(es) for IsSendPropDirectlyAddressable.", g_hPatches.Length);
}

public void OnPluginEnd()
{
	if (g_hPatches == null)
		return;

	for (int i = 0; i < g_hPatches.Length; i++)
	{
		MemoryPatch hPatch = g_hPatches.Get(i);
		if (hPatch != null)
		{
			hPatch.Disable();
			delete hPatch;
		}
	}

	delete g_hPatches;
}

void ApplyPatch(GameData gd, const char[] sPatchName, const char[] sSigName, bool bRequired)
{
	if (!bRequired && gd.GetMemSig(sSigName) == Address_Null)
		return;

	MemoryPatch hPatch = MemoryPatch.CreateFromConf(gd, sPatchName);
	if (hPatch == null)
	{
		if (!bRequired)
			return;

		delete gd;
		OnPluginEnd();
		SetFailState("Could not create MemoryPatch \"%s\" from \"%s\"", sPatchName, GAMEDATA_FILE);
	}

	if (!hPatch.Validate())
	{
		delete hPatch;
		delete gd;
		OnPluginEnd();
		SetFailState("Failed to validate MemoryPatch \"%s\" in \"%s\"", sPatchName, GAMEDATA_FILE);
	}

	if (!hPatch.Enable())
	{
		delete hPatch;
		delete gd;
		OnPluginEnd();
		SetFailState("Failed to enable MemoryPatch \"%s\" in \"%s\"", sPatchName, GAMEDATA_FILE);
	}

	g_hPatches.Push(hPatch);
}
