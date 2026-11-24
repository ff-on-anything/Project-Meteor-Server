using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Xunit;

namespace Meteor.Map.Tests.Formulas
{
    // Every function in the formulas, stats and actions tables has a test, or a reason here why
    // it is tested elsewhere.
    [Collection("engines")]
    public sealed class FormulaCoverageTests
    {
        private static readonly Dictionary<string, string> Exempt = new Dictionary<string, string>
        {
            ["actions.setPhysicalRates"] = "fills a CommandResult; mechanism test (M3)",
            ["actions.autoAttack"] = "runs DoAction on a CommandResult; mechanism test (M3)",
            ["stats.gearTotals"] = "reads equipment and item data objects; mechanism test (M3)",
            ["stats.addMateria"] = "reads item data objects; mechanism test (M3)",
            ["stats.materiaItemId"] = "lookup used by addMateria",
            ["stats.applyMobBaseStats"] = "sets stats on a BattleNpc; mechanism test (M3)",
            ["actions.attackSpell"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.autoAttackElement"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.commandTargets"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.enfeebleSpell"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.hatesCaster"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.hatingEnemies"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.healAbility"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.healSpell"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.isHostile"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.monsterMove"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.physicalWeaponskill"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.positionalMet"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.rangedShot"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.setKnockback"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.setMagicRates"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.skillCritBonus"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.spreadEnmity"] = "run through the command scripts by EngineCommandSweepTests",
            ["actions.statusAbility"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.affinityMult"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.defendedHit"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.defenseSlope"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.directionMult"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.elementOf"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.fixedEnmity"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.lowLevelSwing"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.magicStatRatio"] = "run through the command scripts by EngineCommandSweepTests",
            ["formulas.spellUnit"] = "run through the command scripts by EngineCommandSweepTests",
        };

        private readonly FormulaScript lua;

        public FormulaCoverageTests(EngineFixture engines)
        {
            lua = new FormulaScript(engines);
        }

        [Fact]
        public void EveryFormulaHasATest()
        {
            var functions = lua.Names("formulaFunctions");
            var covered = typeof(FormulaCoverageTests).Assembly.GetTypes()
                .SelectMany(t => t.GetCustomAttributes<CoversAttribute>())
                .SelectMany(a => a.Functions)
                .ToHashSet();
            var untested = functions.Where(f => !covered.Contains(f) && !Exempt.ContainsKey(f)).ToList();
            Assert.True(untested.Count == 0, "No test covers: " + string.Join(", ", untested));
            var stale = covered.Concat(Exempt.Keys).Where(f => !functions.Contains(f)).ToList();
            Assert.True(stale.Count == 0, "Covers or Exempt names a function that doesn't exist: " + string.Join(", ", stale));
        }
    }
}
