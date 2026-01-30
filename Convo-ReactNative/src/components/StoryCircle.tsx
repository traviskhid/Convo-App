import React from 'react';
import { View, Text, Image, StyleSheet, TouchableOpacity } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Ionicons } from '@expo/vector-icons';
import { Story } from '../models';
import { THEME } from '../constants/theme';

interface StoryCircleProps {
    story?: Story;
    isCurrentUser?: boolean;
    onPress: () => void;
}

export default function StoryCircle({ story, isCurrentUser, onPress }: StoryCircleProps) {
    if (isCurrentUser) {
        return (
            <TouchableOpacity style={styles.container} onPress={onPress}>
                <View style={styles.imageContainer}>
                    <Image
                        source={{ uri: 'https://i.pravatar.cc/150?u=u1' }} // Mock current user image
                        style={styles.image}
                    />
                    <View style={styles.addButton}>
                        <Ionicons name="add-circle" size={24} color={THEME.colors.primary} />
                    </View>
                </View>
                <Text style={styles.username}>Your Story</Text>
            </TouchableOpacity>
        );
    }

    if (!story) return null;

    const hasNewStory = story.hasNewStory;

    return (
        <TouchableOpacity style={styles.container} onPress={onPress}>
            <View style={styles.gradientContainer}>
                {hasNewStory ? (
                    <LinearGradient
                        colors={['#F58529', '#DD2A7B', '#8134AF', '#515BD4']} // Instagram-like gradient
                        start={{ x: 0, y: 1 }}
                        end={{ x: 1, y: 0 }}
                        style={styles.gradient}
                    >
                        <View style={styles.whiteBorder}>
                            <Image source={{ uri: story.user.profileImage }} style={styles.image} />
                        </View>
                    </LinearGradient>
                ) : (
                    <View style={[styles.gradient, { backgroundColor: THEME.colors.border }]}>
                        <View style={styles.whiteBorder}>
                            <Image source={{ uri: story.user.profileImage }} style={styles.image} />
                        </View>
                    </View>
                )}
            </View>
            <Text style={styles.username} numberOfLines={1}>
                {story.user.name.split(' ')[0]}
            </Text>
        </TouchableOpacity>
    );
}

const styles = StyleSheet.create({
    container: {
        alignItems: 'center',
        marginRight: THEME.spacing.m,
        width: 70,
    },
    imageContainer: {
        width: 64,
        height: 64,
        marginBottom: 4,
    },
    gradientContainer: {
        width: 68,
        height: 68,
        marginBottom: 4,
        justifyContent: 'center',
        alignItems: 'center',
    },
    gradient: {
        width: 68,
        height: 68,
        borderRadius: 34,
        justifyContent: 'center',
        alignItems: 'center',
    },
    whiteBorder: {
        width: 62,
        height: 62,
        borderRadius: 31,
        backgroundColor: THEME.colors.background,
        justifyContent: 'center',
        alignItems: 'center',
    },
    image: {
        width: 56,
        height: 56,
        borderRadius: 28,
    },
    addButton: {
        position: 'absolute',
        bottom: 0,
        right: 0,
        backgroundColor: THEME.colors.background,
        borderRadius: 12,
    },
    username: {
        fontSize: THEME.fontSize.xs,
        color: THEME.colors.text,
        textAlign: 'center',
    },
});
