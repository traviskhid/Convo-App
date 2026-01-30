import React from 'react';
import { View, Text, Image, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { Chat } from '../models';
import { THEME } from '../constants/theme';
import { formatDistanceToNow } from 'date-fns';

interface ChatRowProps {
    chat: Chat;
    onPress: () => void;
}

export default function ChatRow({ chat, onPress }: ChatRowProps) {
    const otherParticipant = chat.participants[0]; // Simplified for 1-on-1
    const isUnread = chat.unreadCount > 0;

    return (
        <TouchableOpacity style={styles.container} onPress={onPress}>
            <Image source={{ uri: otherParticipant.profileImage }} style={styles.avatar} />

            <View style={styles.content}>
                <View style={styles.header}>
                    <Text style={[styles.name, isUnread && styles.unreadName]}>
                        {otherParticipant.name}
                    </Text>
                    <Text style={[styles.time, isUnread && styles.unreadTime]}>
                        {chat.lastMessage ? formatDistanceToNow(chat.lastMessage.timestamp, { addSuffix: false }) : ''}
                    </Text>
                </View>

                <View style={styles.footer}>
                    <Text style={[styles.message, isUnread && styles.unreadMessage]} numberOfLines={1}>
                        {chat.lastMessage?.text || 'No messages yet'}
                    </Text>

                    {isUnread && (
                        <View style={styles.badge}>
                            <Text style={styles.badgeText}>{chat.unreadCount}</Text>
                        </View>
                    )}
                </View>
            </View>
        </TouchableOpacity>
    );
}

const styles = StyleSheet.create({
    container: {
        flexDirection: 'row',
        padding: THEME.spacing.m,
        backgroundColor: THEME.colors.background,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
    },
    avatar: {
        width: 50,
        height: 50,
        borderRadius: 25,
        marginRight: THEME.spacing.m,
    },
    content: {
        flex: 1,
        justifyContent: 'center',
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        marginBottom: 4,
    },
    name: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
        fontWeight: '500',
    },
    unreadName: {
        fontWeight: 'bold',
    },
    time: {
        fontSize: THEME.fontSize.s,
        color: THEME.colors.textSecondary,
    },
    unreadTime: {
        color: THEME.colors.primary,
        fontWeight: '600',
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
    },
    message: {
        fontSize: THEME.fontSize.s,
        color: THEME.colors.textSecondary,
        flex: 1,
        marginRight: THEME.spacing.s,
    },
    unreadMessage: {
        color: THEME.colors.text,
        fontWeight: '500',
    },
    badge: {
        backgroundColor: THEME.colors.primary,
        borderRadius: 10,
        minWidth: 20,
        height: 20,
        justifyContent: 'center',
        alignItems: 'center',
        paddingHorizontal: 6,
    },
    badgeText: {
        color: '#FFF',
        fontSize: 10,
        fontWeight: 'bold',
    },
});
