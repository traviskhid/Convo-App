import React, { useState } from 'react';
import { View, Text, StyleSheet, TextInput, TouchableOpacity, ActivityIndicator, Alert, KeyboardAvoidingView, Platform } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../../constants/theme';
import { Ionicons } from '@expo/vector-icons';

export default function ForgotPasswordScreen() {
    const navigation = useNavigation();
    const [email, setEmail] = useState('');
    const [isLoading, setIsLoading] = useState(false);
    const [isSuccess, setIsSuccess] = useState(false);

    const handleSendResetLink = () => {
        if (!email) {
            Alert.alert('Error', 'Please enter your email address');
            return;
        }

        setIsLoading(true);

        // Simulate API call
        setTimeout(() => {
            setIsLoading(false);
            setIsSuccess(true);
        }, 1500);
    };

    return (
        <SafeAreaView style={styles.container}>
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={styles.content}
            >
                {/* Back Button */}
                <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
                    <Ionicons name="arrow-back" size={24} color={THEME.colors.text} />
                </TouchableOpacity>

                <View style={styles.header}>
                    <Ionicons name="lock-closed" size={60} color={THEME.colors.primary} style={{ alignSelf: 'center', marginBottom: 20 }} />
                    <Text style={styles.title}>Forgot Password?</Text>
                    <Text style={styles.subtitle}>
                        Enter your email address and we'll send you a link to reset your password.
                    </Text>
                </View>

                {isSuccess ? (
                    <View style={styles.successContainer}>
                        <Ionicons name="checkmark-circle" size={50} color={THEME.colors.success} />
                        <Text style={styles.successTitle}>Reset link sent!</Text>
                        <Text style={styles.successText}>Check your email for instructions to reset your password.</Text>

                        <TouchableOpacity
                            style={styles.button}
                            onPress={() => navigation.goBack()}
                        >
                            <Text style={styles.buttonText}>Back to Login</Text>
                        </TouchableOpacity>
                    </View>
                ) : (
                    <View style={styles.form}>
                        <View style={styles.inputContainer}>
                            <Ionicons name="mail-outline" size={20} color={THEME.colors.textSecondary} style={styles.icon} />
                            <TextInput
                                style={styles.input}
                                placeholder="Email"
                                value={email}
                                onChangeText={setEmail}
                                autoCapitalize="none"
                                keyboardType="email-address"
                            />
                        </View>

                        <TouchableOpacity
                            style={[styles.button, isLoading && styles.buttonDisabled]}
                            onPress={handleSendResetLink}
                            disabled={isLoading}
                        >
                            {isLoading ? (
                                <ActivityIndicator color="#FFF" />
                            ) : (
                                <Text style={styles.buttonText}>Send Reset Link</Text>
                            )}
                        </TouchableOpacity>
                    </View>
                )}
            </KeyboardAvoidingView>
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    content: {
        flex: 1,
        padding: THEME.spacing.xl,
        justifyContent: 'center',
    },
    backButton: {
        position: 'absolute',
        top: 60,
        left: 20,
        zIndex: 1,
    },
    header: {
        marginBottom: THEME.spacing.xxl,
        alignItems: 'center',
    },
    title: {
        fontSize: 28,
        fontWeight: 'bold',
        color: THEME.colors.text,
        marginBottom: THEME.spacing.s,
        textAlign: 'center',
    },
    subtitle: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.textSecondary,
        textAlign: 'center',
        paddingHorizontal: THEME.spacing.l,
    },
    form: {
        gap: THEME.spacing.l,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        backgroundColor: THEME.colors.surface,
        borderRadius: THEME.borderRadius.m,
        paddingHorizontal: THEME.spacing.m,
        height: 50,
        borderWidth: 1,
        borderColor: THEME.colors.border,
    },
    icon: {
        marginRight: THEME.spacing.s,
    },
    input: {
        flex: 1,
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
    },
    button: {
        backgroundColor: THEME.colors.primary,
        height: 50,
        borderRadius: THEME.borderRadius.m,
        justifyContent: 'center',
        alignItems: 'center',
        marginTop: THEME.spacing.m,
    },
    buttonDisabled: {
        opacity: 0.7,
    },
    buttonText: {
        color: '#FFF',
        fontSize: THEME.fontSize.m,
        fontWeight: 'bold',
    },
    successContainer: {
        alignItems: 'center',
        justifyContent: 'center',
        padding: THEME.spacing.l,
        backgroundColor: 'rgba(76, 175, 80, 0.1)',
        borderRadius: THEME.borderRadius.l,
        gap: THEME.spacing.m,
    },
    successTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.success,
    },
    successText: {
        textAlign: 'center',
        color: THEME.colors.textSecondary,
        fontSize: THEME.fontSize.m,
    },
});
