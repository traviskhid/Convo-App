import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { THEME } from '../constants/theme';
import { SafeAreaView } from 'react-native-safe-area-context';

import { useNavigation } from '@react-navigation/native';

export default function CreateScreen() {
    const navigation = useNavigation();

    const options = [
        { id: 'post', title: 'New Post', icon: 'images', color: '#4A90E2', screen: 'PostCreator' },
        { id: 'story', title: 'New Story', icon: 'camera', color: '#E1306C', screen: 'StoryCreator' },
        { id: 'local', title: 'Local Post', icon: 'location', color: '#34C759', screen: 'PostCreator' }, // Reusing PostCreator for now
        { id: 'live', title: 'Go Live', icon: 'radio', color: '#FF3B30', screen: 'LiveStream' },
    ];

    const handlePress = (option: any) => {
        if (option.screen) {
            navigation.navigate(option.screen as never);
        }
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <Text style={styles.headerTitle}>Create</Text>
            </View>

            <View style={styles.grid}>
                {options.map((option) => (
                    <TouchableOpacity
                        key={option.id}
                        style={styles.card}
                        onPress={() => handlePress(option)}
                    >
                        <View style={[styles.iconContainer, { backgroundColor: option.color }]}>
                            <Ionicons name={option.icon as any} size={32} color="#FFF" />
                        </View>
                        <Text style={styles.cardTitle}>{option.title}</Text>
                    </TouchableOpacity>
                ))}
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
        padding: THEME.spacing.l,
        alignItems: 'center',
    },
    headerTitle: {
        fontSize: THEME.fontSize.xl,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    grid: {
        flexDirection: 'row',
        flexWrap: 'wrap',
        padding: THEME.spacing.m,
        justifyContent: 'space-between',
    },
    card: {
        width: '48%',
        backgroundColor: THEME.colors.surface,
        borderRadius: THEME.borderRadius.l,
        padding: THEME.spacing.l,
        alignItems: 'center',
        marginBottom: THEME.spacing.m,
    },
    iconContainer: {
        width: 64,
        height: 64,
        borderRadius: 32,
        justifyContent: 'center',
        alignItems: 'center',
        marginBottom: THEME.spacing.m,
    },
    cardTitle: {
        fontSize: THEME.fontSize.m,
        fontWeight: '600',
        color: THEME.colors.text,
    },
});
