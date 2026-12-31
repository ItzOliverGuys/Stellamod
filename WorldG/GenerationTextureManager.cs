using ReLogic.Content;
using System;
using System.Collections.Generic;
using System.IO;
using Terraria;
using Terraria.ModLoader;

namespace Stellamod.WorldG;

[Autoload]
public class GenerationTextureManager : ModSystem
{
    public static GenerationTextureManager Instance { get; private set; }
    public Dictionary<string, GenerationPrefab> Prefabs { get; private set; }
    public override void Load()
    {
        base.Load();
        Instance = this;
        Prefabs = new Dictionary<string, GenerationPrefab>();
        if (!Main.dedServ)
            Main.QueueMainThreadAction(LoadPrefabAssets);
    }
    public override void Unload()
    {
        base.Unload();
        Instance = null;
        Prefabs = null;
        if (!Main.dedServ)
            Main.QueueMainThreadAction(UnloadPrefabAssets);
    }

    private void UnloadPrefabAssets()
    {

    }
    private void LoadPrefabAssets()
    {
        Prefabs = new Dictionary<string, GenerationPrefab>();
        Mod mod = Stellamod.Instance;
        foreach (var file in mod.GetFileNames())
        {
            if (file.Contains("WorldGenTextures/"))
            {
                string path = "Stellamod/" + file;
                path = path.Replace(".rawimg", "");
                Asset<Texture2D> worldGenTexture = ModContent.Request<Texture2D>(path, AssetRequestMode.ImmediateLoad);
                GenerationPrefab prefab = new GenerationPrefab(Path.GetFileNameWithoutExtension(file), worldGenTexture);
                Prefabs.Add(prefab.Name, prefab);
            }
        }
    }

    public GenerationPrefab GetPrefab(string name)
    {
        // Dedicated servers have no texture assets, so prefab passes get null.
        if (Prefabs == null)
            return null;
        return Prefabs.TryGetValue(name, out GenerationPrefab prefab) ? prefab : null;
    }
}
