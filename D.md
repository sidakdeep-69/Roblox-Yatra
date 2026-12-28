# Phase D • Party trekking

> Archived setup. For the current build, follow [Geography.md](Geography.md). Do not reuse a C-Massif bake.


Rojo syncs the new ModuleScript ServerScriptService.Party, LocalScript StarterPlayer.StarterPlayerScripts.PartyPanel, and changes to ServerScriptService.Trail (Script) and ServerScriptService.Dome (ModuleScript). Trail creates ReplicatedStorage.YatraParty (RemoteEvent). No changes to terrain, saved profile format, product IDs or datastore configuration.

Start from the previous working Phase C place. Save a backup in Edit mode. Run git pull --ff-only in the project and restart the same Rojo server so it reads the added mappings. Reconnect before Play. The existing C-Massif bake is compatible. Older bakes still require the unbaked source. Check Output for [Yatra D].

## Studio acceptance

1. Run Server & Clients with two clients in an isolated test place. Use the Party button and invite the other player. Decline once, then retry after 15 seconds. Invitations expire after 30 seconds. Only the leader can invite or remove members. Test four members and a rejected fifth. Disconnect the leader. The next player takes over. Parties end when only one player remains and do not persist across servers.
2. Watch the teammate marker up to 260 studs while their avatar streams in. Check route distance and health in the panel. Walk inside 14 studs and look for Party +. Heat gains up to 0.32 points per second before cold drain, regardless of group size. Walk away to disable it.
3. Both register. Use supplies, then select a teammate within 12 studs. Giving food, water or medicine consumes one item immediately and adds up to 48 food, 55 water or 45 HP. Oxygen transfers up to 15 points on the Dome with a 20-point reserve. Check full stats, lack of stock, ropes, distance and collapsed states. No revives or shared climbing.
4. With matching quest stages, walk together and confirm each NPC task within 10 studs of each other. Meena → Hari → medic. Asha → orange beacon → Tara. Every member must independently satisfy the existing requirements. Matching participants completing the final step together each get 30 extra coins. Repeat the last prompt and verify no extra coins. A solo player retains normal rewards.
5. At the ladder and broken snow crossings, fall into a gap. Check immediate death at the fall threshold, no purchase menu, and automatic return to the last Dome camp. Other types of collapse retain existing solo recovery. Test an ordinary fall, free camp recovery, solo summit and both rope walls.
6. Check touch controls in portrait and landscape. Test with streaming enabled and teammates outside streaming range. Compare client and server frame times to your Phase C baseline. Portable tests use mock characters and cannot measure Studio physics, networking, UI layout or frame times.
