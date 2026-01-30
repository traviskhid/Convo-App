import React, { useState } from 'react';
import { View, Text, StyleSheet, TextInput, TouchableOpacity, Alert } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';

export default function PostCreatorScreen() {
    const navigation = useNavigation();
    const [text, setText] = useState('');

    const handlePost = () => {
        Alert.alert("Success", "Post created!", [
            { text: "OK", onPress: () => navigation.goBack() }
        ]);
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <TouchableOpacity onPress={() => navigation.goBack()}>
                    <Text style={styles.cancelText}>Cancel</Text>
                </TouchableOpacity>
                <Text style={styles.headerTitle}>New Post</Text>
                <TouchableOpacity onPress={handlePost} disabled={text.length === 0}>
                    <Text style={[styles.postText, text.length === 0 && styles.disabledText]}>Post</Text>
                </TouchableOpacity>
            </View>

            <View style={styles.content}>
                <TextInput
                    style={styles.input}
                    placeholder="What's on your mind?"
                    placeholderTextColor={THEME.colors.textSecondary}
                    multiline
                    value={text}
                    onChangeText={setText}
                    autoFocus
                />
            </View>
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
        justifyContent: 'space-between',
        alignItems: 'center',
        padding: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.border,
    },
    headerTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    cancelText: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.textSecondary,
    },
    postText: {
        fontSize: THEME.fontSize.m,
        fontWeight: 'bold',
        color: THEME.colors.primary,
    },
    disabledText: {
        color: THEME.colors.textSecondary,
        opacity: 0.5,
    },
    content: {
        padding: THEME.spacing.m,
        flex: 1,
    },
    input: {
        fontSize: THEME.fontSize.l,
        color: THEME.colors.text,
        minHeight: 150,
        textAlignVertical: 'top',
    },
});
