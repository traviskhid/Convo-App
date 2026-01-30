import { Dimensions } from 'react-native';

const { width, height } = Dimensions.get('window');

export const COLORS = {
    primary: '#007AFF', // iOS Blue
    secondary: '#5856D6', // iOS Purple
    success: '#34C759',
    warning: '#FF9500',
    danger: '#FF3B30',
    info: '#5AC8FA',

    background: '#FFFFFF',
    backgroundDark: '#000000',
    surface: '#F2F2F7',
    surfaceDark: '#1C1C1E',

    text: '#000000',
    textDark: '#FFFFFF',
    textSecondary: '#8E8E93',
    textTertiary: '#C7C7CC',

    border: '#C6C6C8',
    borderDark: '#38383A',

    // Social Brand Colors
    facebook: '#1877F2',
    instagram: '#E1306C', // Gradient usually
    twitter: '#1DA1F2',
    whatsapp: '#25D366',
    snapchat: '#FFFC00',

    // Jodel-style pastel colors
    pastelRed: '#FF6B6B',
    pastelOrange: '#FFAD60',
    pastelYellow: '#FFEEAD',
    pastelGreen: '#96CEB4',
    pastelBlue: '#4D96FF',
    pastelPurple: '#D4A5A5',
};

export const SPACING = {
    xs: 4,
    s: 8,
    m: 12,
    l: 16,
    xl: 24,
    xxl: 32,
};

export const FONT_SIZE = {
    xs: 12,
    s: 14,
    m: 16,
    l: 18,
    xl: 20,
    xxl: 24,
    xxxl: 32,
};

export const BORDER_RADIUS = {
    s: 4,
    m: 8,
    l: 12,
    xl: 16,
    xxl: 24,
    round: 9999,
};

export const LAYOUT = {
    window: {
        width,
        height,
    },
    isSmallDevice: width < 375,
};

export const SHADOWS = {
    light: {
        shadowColor: '#000',
        shadowOffset: {
            width: 0,
            height: 2,
        },
        shadowOpacity: 0.1,
        shadowRadius: 3.84,
        elevation: 2,
    },
    medium: {
        shadowColor: '#000',
        shadowOffset: {
            width: 0,
            height: 4,
        },
        shadowOpacity: 0.15,
        shadowRadius: 5.46,
        elevation: 4,
    },
    dark: {
        shadowColor: '#000',
        shadowOffset: {
            width: 0,
            height: 6,
        },
        shadowOpacity: 0.2,
        shadowRadius: 6.68,
        elevation: 6,
    },
};

export const THEME = {
    colors: COLORS,
    spacing: SPACING,
    fontSize: FONT_SIZE,
    borderRadius: BORDER_RADIUS,
    layout: LAYOUT,
    shadows: SHADOWS,
};
