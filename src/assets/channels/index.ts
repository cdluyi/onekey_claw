// ABOUTME: Channel icon registry mapping channel types to brand logo assets.
// ABOUTME: Exports channelIcons record and getChannelIconUrl() lookup function.

import type { ChannelType } from '@/types/channel';

import telegram from './telegram.svg';
import discord from './discord.svg';
import whatsapp from './whatsapp.svg';
import dingtalk from './dingtalk.png';
import feishu from './feishu.png';

export const channelIcons: Record<string, string> = {
    telegram,
    discord,
    whatsapp,
    dingtalk,
    feishu,
};

export function getChannelIconUrl(type: ChannelType | string): string | undefined {
    return channelIcons[type];
}
