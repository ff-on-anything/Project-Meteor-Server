/*
===========================================================================
Copyright (C) 2015-2019 Project Meteor Dev Team

This file is part of Project Meteor Server.

Project Meteor Server is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Project Meteor Server is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with Project Meteor Server. If not, see <https:www.gnu.org/licenses/>.
===========================================================================
*/

using Meteor.Map.actors.director;
using Meteor.Map.Actors;
using Meteor.Map.lua;
using System;
using System.Collections.Generic;
using Meteor.Common;
using Meteor.Map.packets.send.actor;

namespace Meteor.Map.actors.area
{

    class PrivateAreaContent : PrivateArea
    {
        private Director currentDirector;
        private bool isContentFinished = false;

        public static PrivateAreaContent CreateContentArea(String scriptPath)
        {
            return null;
        }

        public PrivateAreaContent(Zone parent, string classPath, string privateAreaName, int privateAreaType, Director director, Player contentStarter) //TODO: Make it a list
            : base(parent, classPath, privateAreaName, privateAreaType, false, 0)
        {
            currentDirector = director;
            LuaEngine.GetInstance().CallLuaFunction(contentStarter, this, "onCreate", false, currentDirector);
        }

        private readonly bool instanceRaid;

        // An instance raid binds with its own area class (RaidDungeonSimple), not the zone's, and is
        // named like retail's "_areaMaster@0F001" (zone 0x0F0, level 01).
        public PrivateAreaContent(Zone parent, string areaClassPath, string privateAreaName, ushort music, Director director, Player contentStarter)
            : base(parent, areaClassPath, privateAreaName, 0, false, music)
        {
            currentDirector = director;
            instanceRaid = true;
            Name = String.Format("_areaMaster@{0:X5}", (parent.ZoneId << 8) | 1);
            LuaEngine.GetInstance().CallLuaFunction(contentStarter, this, "onCreate", false, currentDirector);
        }

        public bool IsInstanceRaid() => instanceRaid;

        // Retail Bowl of Embers areaMaster init: the zone layout with the area name, type 0 and
        // isInstanceRaid set.
        public override SubPacket CreateScriptBindPacket()
        {
            if (!instanceRaid)
                return base.CreateScriptBindPacket();
            List<LuaParam> lParams = LuaUtils.CreateLuaParamList(classPath, false, true, ZoneName, GetPrivateAreaName(), 0,
                canRideChocobo ? (byte)1 : (byte)0, canStealth, isInn, false, false, false, true, true, false);
            return ActorInstantiatePacket.BuildPacket(Id, Name, className, lParams);
        }

        public Director GetContentDirector()
        {
            return currentDirector;
        }

        public void ContentFinished()
        {
            isContentFinished = true;
        }

        public void CheckDestroy()
        {
            lock (mActorList)
            {
                if (isContentFinished)
                {
                    bool noPlayersLeft = true;
                    foreach (Actor a in mActorList.Values)
                    {
                        if (a is Player)
                            noPlayersLeft = false;
                    }
                    if (noPlayersLeft)
                        GetParentZone().DeleteContentArea(this);
                }
            }
        }

    }
}
