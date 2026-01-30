import React, { useState, useEffect, useRef } from 'react';
import {
    View,
    Text,
    StyleSheet,
    Image,
    Dimensions,
    TouchableOpacity,
    TextInput,
    Animated,
    KeyboardAvoidingView,
    Platform
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useNavigation, useRoute } from '@react-navigation/native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { THEME } from '../constants/theme';
import { formatDistanceToNow } from 'date-fns';

const { width, height } = Dimensions.get('window');

export default function StoryViewerScreen() {
    const navigation = useNavigation();
    const route = useRoute();
    const { story } = route.params as any;

    // Progress Animation
    const progress = useRef(new Animated.Value(0)).current;

    useEffect(() => {
        startProgress();
    }, []);

    const startProgress = () => {
        Animated.timing(progress, {
            toValue: 1,
            duration: 5000, // 5 seconds per story
            useNativeDriver: false,
        }).start(({ finished }) => {
            if (finished) {
                navigation.goBack();
            }
        });
    };

    const handleClose = () => {
        navigation.goBack();
    };

    if (!story) return null;

    return (
        <View style={styles.container}>
            <Image
                source={{ uri: story.imageURL }}
                style={styles.image}
                resizeMode="cover"
            />

            <LinearGradient
                colors={['rgba(0,0,0,0.4)', 'transparent', 'transparent', 'rgba(0,0,0,0.6)']}
                style={styles.overlay}
            >
                <SafeAreaView style={styles.safeArea}>
                    {/* Progress Bar */}
                    <View style={styles.progressBarContainer}>
                        <Animated.View
                            style={[
                                styles.progressBar,
                                {
                                    width: progress.interpolate({
                                        inputRange: [0, 1],
                                        outputRange: [0, width - (THEME.spacing.s * 2)]
                                    })
                                }
                            ]}
                        />
                    </View>

                    {/* Header */}
                    <View style={styles.header}>
                        <View style={styles.userInfo}>
                            <Image source={{ uri: story.user.profileImage }} style={styles.avatar} />
                            <Text style={styles.username}>{story.user.name}</Text>
                            <Text style={styles.time}>
                                {formatDistanceToNow(story.createdAt, { addSuffix: true })}
                            </Text>
                        </View>
                        <TouchableOpacity onPress={handleClose} style={styles.closeButton}>
                            <Ionicons name="close" size={28} color="#FFF" />
                        </TouchableOpacity>
                    </View>

                    <View style={styles.spacer} />

                    {/* Footer / Reply */}
                    <KeyboardAvoidingView
                        behavior={Platform.OS === "ios" ? "padding" : "height"}
                        keyboardVerticalOffset={20}
                        style={styles.footer}
                    >
                        <TextInput
                            style={styles.input}
                            placeholder="Send a message..."
                            placeholderTextColor="#FFF"
                        />
                        <TouchableOpacity>
                            <Ionicons name="heart-outline" size={28} color="#FFF" />
                        </TouchableOpacity>
                        <TouchableOpacity>
                            <Ionicons name="paper-plane-outline" size={28} color="#FFF" />
                        </TouchableOpacity>
                    </KeyboardAvoidingView>
                </SafeAreaView>
            </LinearGradient>
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#000',
    },
    image: {
        width: width,
        height: height,
        position: 'absolute',
    },
    overlay: {
        flex: 1,
    },
    safeArea: {
        flex: 1,
    },
    progressBarContainer: {
        height: 3,
        backgroundColor: 'rgba(255,255,255,0.3)',
        marginHorizontal: THEME.spacing.s,
        borderRadius: 2,
        marginBottom: THEME.spacing.m,
        marginTop: THEME.spacing.xs,
    },
    progressBar: {
        height: '100%',
        backgroundColor: '#FFF',
        borderRadius: 2,
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        paddingHorizontal: THEME.spacing.m,
    },
    userInfo: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    avatar: {
        width: 32,
        height: 32,
        borderRadius: 16,
        marginRight: THEME.spacing.s,
        borderWidth: 1,
        borderColor: '#FFF',
    },
    username: {
        color: '#FFF',
        fontWeight: 'bold',
        fontSize: THEME.fontSize.m,
        marginRight: THEME.spacing.s,
    },
    time: {
        color: 'rgba(255,255,255,0.7)',
        fontSize: THEME.fontSize.s,
    },
    closeButton: {
        padding: 4,
    },
    spacer: {
        flex: 1,
    },
    footer: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: THEME.spacing.m,
        gap: THEME.spacing.m,
    },
    input: {
        flex: 1,
        height: 44,
        borderWidth: 1,
        borderColor: 'rgba(255,255,255,0.5)',
        borderRadius: 22,
        paddingHorizontal: THEME.spacing.l,
        color: '#FFF',
        fontSize: THEME.fontSize.m,
    },
});
