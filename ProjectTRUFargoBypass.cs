using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using MonoMod.RuntimeDetour;
using Terraria.ModLoader;
using Terraria.ModLoader.Core;

namespace ProjectTRUFargoBypass;

public sealed class ProjectTRUFargoBypass : Mod
{
    private const string TranslationMod = "CalamityRuTranslate";
    private readonly List<Hook> hooks = new();
    private int excludedTypes;

    public override void Load()
    {
        if (!ModLoader.TryGetMod(TranslationMod, out Mod translation)) {
            Logger.Info("Project tRU is disabled; ProjectRu - Fargo Fix is inactive.");
            return;
        }

        try {
            // Project tRU discovers both content and its own UI patchers through
            // this method. Exclude old Fargo patchers before their constructors
            // or reflection can resolve UI classes removed in Souls 2.0.
            MethodInfo getTypes = typeof(AssemblyManager).GetMethod(
                nameof(AssemblyManager.GetLoadableTypes),
                BindingFlags.Public | BindingFlags.Static,
                null, new[] { typeof(Assembly) }, null)
                ?? throw new MissingMethodException("AssemblyManager.GetLoadableTypes(Assembly)");
            hooks.Add(new Hook(getTypes,
                (Func<Func<Assembly, Type[]>, Assembly, Type[]>)FilterTranslationTypes));

            // Only Project tRU sees these two mods as absent. This also skips
            // its Fargo armor previews and item gender lookups. The actual
            // loaded mod list and all Fargo gameplay stay intact.
            Type instances = RequiredType(translation.Code, TranslationMod + ".Common.ModInstances");
            foreach (string name in new[] { "Fargowiltas", "FargowiltasSouls" }) {
                MethodInfo getter = instances.GetProperty(name,
                    BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static)?.GetGetMethod(true)
                    ?? throw new MissingMethodException(instances.FullName, "get_" + name);
                hooks.Add(new Hook(getter, (Func<Func<Mod>, Mod>)HideFargoFromTranslation));
            }

            // Project tRU applies its translations after other mods. Reject
            // only its Fargo files so the native Russian text remains visible,
            // including after changing the game language or reloading it.
            Type fileFilter = RequiredType(translation.Code,
                TranslationMod + ".Mods.Vanilla.MonoMod.LoadTranslationsPatch");
            MethodInfo isEnabled = fileFilter.GetMethod("IsEnabled",
                BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic,
                null, new[] { typeof(TmodFile.FileEntry) }, null)
                ?? throw new MissingMethodException(fileFilter.FullName, "IsEnabled");
            hooks.Add(new Hook(isEnabled,
                (Func<Func<TmodFile.FileEntry, bool>, TmodFile.FileEntry, bool>)FilterTranslationFile));

            // The cache already exists at this stage; count without invoking
            // constructors or inspecting the signatures of excluded classes.
            AssemblyManager.GetLoadableTypes(translation.Code);
            Logger.Info($"ProjectRu - Fargo Fix active for Project tRU {translation.Version}: " +
                $"{excludedTypes} legacy types excluded; Fargo translation files blocked.");
        }
        catch {
            DisposeHooks();
            throw;
        }
    }

    private Type[] FilterTranslationTypes(Func<Assembly, Type[]> original, Assembly assembly)
    {
        Type[] types = original(assembly);
        if (!string.Equals(assembly.GetName().Name, TranslationMod, StringComparison.Ordinal))
            return types;

        Type[] filtered = types.Where(type => !IsFargoTranslationType(type.FullName ?? "")).ToArray();
        excludedTypes = types.Length - filtered.Length;
        return filtered;
    }

    private static bool IsFargoTranslationType(string name) =>
        name.StartsWith(TranslationMod + ".Mods.Fargowiltas.", StringComparison.Ordinal) ||
        name.StartsWith(TranslationMod + ".Mods.FargowiltasSouls.", StringComparison.Ordinal) ||
        name == TranslationMod + ".Core.ItemGenderPrefixes.Items.FargoSoulsItems" ||
        name == TranslationMod + ".Core.ItemGenderPrefixes.Creators.FargoSoulsItemsCreator";

    private static Mod HideFargoFromTranslation(Func<Mod> original) => null;

    private static bool FilterTranslationFile(
        Func<TmodFile.FileEntry, bool> original, TmodFile.FileEntry entry)
    {
        string path = entry.Name.Replace('\\', '/');
        if (path.StartsWith("Localization/Fargowiltas/", StringComparison.OrdinalIgnoreCase) ||
            path.StartsWith("Localization/FargowiltasSouls/", StringComparison.OrdinalIgnoreCase))
            return false;
        return original(entry);
    }

    private static Type RequiredType(Assembly assembly, string name) =>
        assembly.GetType(name, throwOnError: true);

    public override void Unload() => DisposeHooks();

    private void DisposeHooks()
    {
        for (int i = hooks.Count - 1; i >= 0; i--)
            hooks[i].Dispose();
        hooks.Clear();
        excludedTypes = 0;
    }
}
