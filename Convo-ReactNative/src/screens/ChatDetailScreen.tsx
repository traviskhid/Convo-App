import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, FlatList, TextInput, TouchableOpacity, KeyboardAvoidingView, Platform } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';
import DataService from '../services/DataService';
import { Message } from '../models';
import { useNavigation, useRoute } from '@react-navigation/native';

import ChatService from '../services/ChatService';

export default function ChatDetailScreen() {
    const navigation = useNavigation();
    const route = useRoute();
    const { chatId } = route.params as { chatId: string };

    const [messages, setMessages] = useState<Message[]>([]);
    const [inputText, setInputText] = useState('');
    const [isTyping, setIsTyping] = useState(false);

    useEffect(() => {
        // Load initial messages
        const chat = DataService.getChats().find(c => c.id === chatId);
        if (chat) {
            setMessages(chat.messages);
            navigation.setOptions({ title: chat.participants[0].name });
        }

        // Connect to ChatService
        ChatService.connect();

        const unsubscribeMessages = ChatService.onMessage((message) => {
            if (message.chatId === chatId) {
                setMessages(prev => [...prev, message]);
            }
        });

        const unsubscribeTyping = ChatService.onTyping((typing) => {
            setIsTyping(typing);
        });

        return () => {
            unsubscribeMessages();
            unsubscribeTyping();
            ChatService.disconnect();
        };
    }, [chatId]);

    const handleSend = () => {
        if (!inputText.trim()) return;

        const newMessage = ChatService.sendMessage(inputText, chatId);
        setMessages(prev => [...prev, newMessage]);
        setInputText('');
    };

    const renderMessage = ({ item }: { item: Message }) => {
        const isMe = item.senderId === 'current-user';

        return (
            <View style={[
                styles.messageContainer,
                isMe ? styles.myMessageContainer : styles.theirMessageContainer
            ]}>
                <View style={[
                    styles.messageBubble,
                    isMe ? styles.myMessageBubble : styles.theirMessageBubble
                ]}>
                    <Text style={[
                        styles.messageText,
                        isMe ? styles.myMessageText : styles.theirMessageText
                    ]}>
                        {item.text}
                    </Text>
                </View>
                <Text style={styles.timestamp}>
                    {item.timestamp.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                </Text>
            </View>
        );
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
                    <Ionicons name="chevron-back" size={24} color={THEME.colors.primary} />
                    <Text style={styles.backText}>Back</Text>
                </TouchableOpacity>
                <Text style={styles.headerTitle}>Chat</Text>
                <View style={{ width: 60 }} />
            </View>

            <FlatList
                data={messages}
                keyExtractor={(item) => item.id}
                renderItem={renderMessage}
                contentContainerStyle={styles.messagesList}
            />

            {isTyping && (
                <View style={styles.typingContainer}>
                    <Text style={styles.typingText}>typing...</Text>
                </View>
            )}

            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                keyboardVerticalOffset={Platform.OS === 'ios' ? 90 : 0}
            >
                <View style={styles.inputContainer}>
                    <TouchableOpacity style={styles.attachButton}>
                        <Ionicons name="add" size={24} color={THEME.colors.primary} />
                    </TouchableOpacity>

                    <TextInput
                        style={styles.input}
                        placeholder="Message..."
                        value={inputText}
                        onChangeText={setInputText}
                        multiline
                    />

                    <TouchableOpacity
                        style={[styles.sendButton, !inputText.trim() && styles.sendButtonDisabled]}
                        onPress={handleSend}
                        disabled={!inputText.trim()}
                    >
                        <Ionicons name="send" size={20} color="#FFF" />
                    </TouchableOpacity>
                </View>
            </KeyboardAvoidingView>
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    header: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'space-between',
        paddingHorizontal: THEME.spacing.m,
        paddingVertical: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
    },
    backButton: {
        flexDirection: 'row',
        alignItems: 'center',
        width: 60,
    },
    backText: {
        color: THEME.colors.primary,
        fontSize: THEME.fontSize.m,
    },
    headerTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    messagesList: {
        padding: THEME.spacing.m,
    },
    messageContainer: {
        marginBottom: THEME.spacing.m,
        maxWidth: '80%',
    },
    myMessageContainer: {
        alignSelf: 'flex-end',
        alignItems: 'flex-end',
    },
    theirMessageContainer: {
        alignSelf: 'flex-start',
        alignItems: 'flex-start',
    },
    messageBubble: {
        padding: THEME.spacing.m,
        borderRadius: 20,
        marginBottom: 4,
    },
    myMessageBubble: {
        backgroundColor: THEME.colors.primary,
        borderBottomRightRadius: 4,
    },
    theirMessageBubble: {
        backgroundColor: THEME.colors.surface,
        borderBottomLeftRadius: 4,
    },
    messageText: {
        fontSize: THEME.fontSize.m,
    },
    myMessageText: {
        color: '#FFF',
    },
    theirMessageText: {
        color: THEME.colors.text,
    },
    timestamp: {
        fontSize: 10,
        color: THEME.colors.textSecondary,
        marginHorizontal: 4,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: THEME.spacing.s,
        borderTopWidth: 1,
        borderTopColor: THEME.colors.surface,
        backgroundColor: THEME.colors.background,
    },
    attachButton: {
        padding: THEME.spacing.s,
    },
    input: {
        flex: 1,
        backgroundColor: THEME.colors.surface,
        borderRadius: 20,
        paddingHorizontal: THEME.spacing.m,
        paddingVertical: 8,
        maxHeight: 100,
        marginHorizontal: THEME.spacing.s,
        fontSize: THEME.fontSize.m,
    },
    sendButton: {
        width: 36,
        height: 36,
        borderRadius: 18,
        backgroundColor: THEME.colors.primary,
        justifyContent: 'center',
        alignItems: 'center',
    },
    sendButtonDisabled: {
        backgroundColor: THEME.colors.textSecondary,
    },
    typingContainer: {
        paddingHorizontal: THEME.spacing.m,
        paddingBottom: THEME.spacing.s,
    },
    typingText: {
        fontSize: 12,
        color: THEME.colors.textSecondary,
        fontStyle: 'italic',
    },
});
