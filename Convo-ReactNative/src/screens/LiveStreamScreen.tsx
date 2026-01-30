import React, { useState } from 'react';
import { View, Text, StyleSheet, TouchableOpacity, Alert } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';

export default function LiveStreamScreen() {
    const navigation = useNavigation();
    const [isLive, setIsLive] = useState(false);

    const toggleLive = () => {
        if (isLive) {
            Alert.alert("End Stream", "Are you sure you want to end your live stream?", [
                { text: "Cancel", style: "cancel" },
                { text: "End", style: "destructive", onPress: () => setIsLive(false) }
            ]);
        } else {
            setIsLive(true);
        }
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <TouchableOpacity onPress={() => navigation.goBack()} disabled={isLive}>
                    <Ionicons name="close" size={28} color={isLive ? "gray" : "#FFF"} />
                </TouchableOpacity>
                <View style={styles.liveIndicator}>
                    <View style={[styles.dot, isLive && styles.liveDot]} />
                    <Text style={styles.liveText}>LIVE</Text>
                </View>
                <View style={{ width: 28 }} />
            </View>

            <View style={styles.content}>
                <Ionicons name="videocam-off" size={80} color={THEME.colors.textSecondary} />
                <Text style={styles.placeholderText}>Camera Preview Would Be Here</Text>

                <TouchableOpacity
                    style={[styles.goLiveButton, isLive && styles.stopButton]}
                    onPress={toggleLive}
                >
                    <Text style={styles.buttonText}>{isLive ? "End Live Video" : "Star Live Video"}</Text>
                </TouchableOpacity>
            </View>
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#000',
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        padding: THEME.spacing.m,
    },
    liveIndicator: {
        flexDirection: 'row',
        alignItems: 'center',
        backgroundColor: 'rgba(255, 255, 255, 0.2)',
        paddingHorizontal: 10,
        paddingVertical: 4,
        borderRadius: 4,
    },
    dot: {
        width: 8,
        height: 8,
        borderRadius: 4,
        backgroundColor: '#FFF',
        marginRight: 6,
    },
    liveDot: {
        backgroundColor: '#FF3B30',
    },
    liveText: {
        color: '#FFF',
        fontWeight: 'bold',
        fontSize: 12,
    },
    content: {
        flex: 1,
        justifyContent: 'center',
        alignItems: 'center',
    },
    placeholderText: {
        color: THEME.colors.textSecondary,
        marginTop: THEME.spacing.m,
        marginBottom: THEME.spacing.xl,
    },
    goLiveButton: {
        backgroundColor: '#FF3B30',
        paddingHorizontal: THEME.spacing.xl,
        paddingVertical: THEME.spacing.m,
        borderRadius: 30,
    },
    stopButton: {
        backgroundColor: '#333',
    },
    buttonText: {
        color: '#FFF',
        fontWeight: 'bold',
        fontSize: THEME.fontSize.m,
    }
});
