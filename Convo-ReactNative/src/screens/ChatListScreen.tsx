import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, FlatList, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';
import DataService from '../services/DataService';
import { Chat } from '../models';
import ChatRow from '../components/ChatRow';

import { useNavigation } from '@react-navigation/native';

export default function ChatListScreen() {
    const navigation = useNavigation();
    const [chats, setChats] = useState<Chat[]>([]);

    useEffect(() => {
        setChats(DataService.getChats());
    }, []);

    const handleChatPress = (chatId: string) => {
        // @ts-ignore - Navigation typing is complex to set up quickly for this MVP
        navigation.navigate('ChatDetail', { chatId });
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <TouchableOpacity>
                    <Text style={styles.editButton}>Edit</Text>
                </TouchableOpacity>
                <Text style={styles.headerTitle}>Chats</Text>
                <TouchableOpacity>
                    <Ionicons name="create-outline" size={24} color={THEME.colors.primary} />
                </TouchableOpacity>
            </View>

            <FlatList
                data={chats}
                keyExtractor={(item) => item.id}
                renderItem={({ item }) => (
                    <ChatRow
                        chat={item}
                        onPress={() => handleChatPress(item.id)}
                    />
                )}
                contentContainerStyle={styles.listContent}
            />
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    header: {
        paddingHorizontal: THEME.spacing.l,
        paddingVertical: THEME.spacing.m,
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
    },
    headerTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    editButton: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.primary,
    },
    listContent: {
        paddingBottom: THEME.spacing.xxl,
    },
});
