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

using System;
using System.IO;

using Meteor.Common;

namespace Meteor.Map.packets.send.player
{
    // Client timers: codes 0x00-0x0F are the content re-entry timers (the characters_timers slots),
    // 0x12 the Return recast, 0x14 the lock retail sends before every warp-begin (0x00E2).
    // The arg is seconds from the packet's timestamp (-1 clears).
    class SetPlayerTimerPacket
    {
        public const ushort OPCODE = 0x0193;
        public const uint PACKET_SIZE = 0x28;

        public const uint CODE_WARP_LOCK = 0x14;

        public static SubPacket BuildPacket(uint playerActorID, uint code, int arg)
        {
            byte[] data = new byte[PACKET_SIZE - 0x20];

            using (MemoryStream mem = new MemoryStream(data))
            {
                using (BinaryWriter binWriter = new BinaryWriter(mem))
                {
                    binWriter.Write((UInt32)code);
                    binWriter.Write((Int32)arg);
                }
            }

            return new SubPacket(OPCODE, playerActorID, data);
        }
    }
}
