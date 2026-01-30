
import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, TextInput, FlatList, TouchableOpacity, ActivityIndicator, Image } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';
import SearchService, { SearchResult } from '../services/SearchService';

const TABS = ['All', 'Posts', 'Users', 'Messages', 'Hashtags'];

export default function SearchScreen() {
  const [searchText, setSearchText] = useState('');
  const [selectedTab, setSelectedTab] = useState(0);
  const [results, setResults] = useState<SearchResult[]>([]);
  const [loading, setLoading] = useState(false);
  const [recentSearches, setRecentSearches] = useState<string[]>([]);

  useEffect(() => {
    loadRecentSearches();
  }, []);

  const loadRecentSearches = () => {
    setRecentSearches(SearchService.getRecentSearches());
  };

  const handleSearch = async () => {
    if (!searchText.trim()) return;

    setLoading(true);
    SearchService.addRecentSearch(searchText);
    loadRecentSearches();

    // Simulate network delay
    setTimeout(async () => {
      const searchResults = await SearchService.search(searchText, getTabType(selectedTab));
      setResults(searchResults);
      setLoading(false);
    }, 500);
  };

  const getTabType = (index: number) => {
    switch (index) {
      case 1: return 'post';
      case 2: return 'user';
      case 3: return 'message';
      case 4: return 'hashtag';
      default: return 'all';
    }
  };

  const renderResultItem = ({ item }: { item: SearchResult }) => (
    <TouchableOpacity style={styles.resultItem}>
      <View style={styles.resultIconContainer}>
        {item.imageURL ? (
          <Image source={{ uri: item.imageURL }} style={styles.resultImage} />
        ) : (
          <View style={styles.resultIconPlaceholder}>
            <Ionicons
              name={item.type === 'hashtag' ? 'pricetag' : 'search'}
              size={20}
              color={THEME.colors.primary}
            />
          </View>
        )}
      </View>
      <View style={styles.resultTextContainer}>
        <Text style={styles.resultTitle}>{item.title}</Text>
        <Text style={styles.resultSubtitle}>{item.subtitle}</Text>
      </View>
      <Ionicons name="chevron-forward" size={20} color={THEME.colors.textSecondary} />
    </TouchableOpacity>
  );

  return (
    <SafeAreaView style={styles.container}>
      {/* Search Bar */}
      <View style={styles.searchHeader}>
        <View style={styles.searchBar}>
          <Ionicons name="search" size={20} color={THEME.colors.textSecondary} />
          <TextInput
            style={styles.input}
            placeholder="Search..."
            value={searchText}
            onChangeText={setSearchText}
            onSubmitEditing={handleSearch}
            returnKeyType="search"
            autoCapitalize="none"
          />
          {searchText.length > 0 && (
            <TouchableOpacity onPress={() => {
              setSearchText('');
              setResults([]);
            }}>
              <Ionicons name="close-circle" size={20} color={THEME.colors.textSecondary} />
            </TouchableOpacity>
          )}
        </View>
      </View>

      {/* Tabs */}
      <View style={styles.tabsContainer}>
        <FlatList
          data={TABS}
          horizontal
          showsHorizontalScrollIndicator={false}
          keyExtractor={(item) => item}
          renderItem={({ item, index }) => (
            <TouchableOpacity
              style={[
                styles.tab,
                selectedTab === index && styles.activeTab
              ]}
              onPress={() => {
                setSelectedTab(index);
                if (searchText) handleSearch();
              }}
            >
              <Text style={[
                styles.tabText,
                selectedTab === index && styles.activeTabText
              ]}>
                {item}
              </Text>
            </TouchableOpacity>
          )}
        />
      </View>

      {/* Content */}
      {loading ? (
        <View style={styles.centerContent}>
          <ActivityIndicator color={THEME.colors.primary} />
        </View>
      ) : searchText.length === 0 ? (
        <View style={styles.recentContainer}>
          <View style={styles.recentHeader}>
            <Text style={styles.sectionTitle}>Recent Searches</Text>
            <TouchableOpacity onPress={() => {
              SearchService.clearRecentSearches();
              loadRecentSearches();
            }}>
              <Text style={styles.clearButton}>Clear All</Text>
            </TouchableOpacity>
          </View>
          {recentSearches.map((search, index) => (
            <TouchableOpacity
              key={index}
              style={styles.recentItem}
              onPress={() => {
                setSearchText(search);
                handleSearch();
              }}
            >
              <Ionicons name="time-outline" size={20} color={THEME.colors.textSecondary} />
              <Text style={styles.recentText}>{search}</Text>
              <TouchableOpacity onPress={() => {
                SearchService.removeRecentSearch(search);
                loadRecentSearches();
              }}>
                <Ionicons name="close" size={16} color={THEME.colors.textSecondary} />
              </TouchableOpacity>
            </TouchableOpacity>
          ))}
        </View>
      ) : (
        <FlatList
          data={results}
          keyExtractor={(item) => item.id}
          renderItem={renderResultItem}
          contentContainerStyle={styles.resultsList}
          ListEmptyComponent={
            <View style={styles.centerContent}>
              <Text style={styles.emptyText}>No results found</Text>
            </View>
          }
        />
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: THEME.colors.background,
  },
  searchHeader: {
    padding: THEME.spacing.m,
    borderBottomWidth: 1,
    borderBottomColor: THEME.colors.surface,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: THEME.colors.surface,
    borderRadius: THEME.borderRadius.l,
    paddingHorizontal: THEME.spacing.m,
    height: 40,
  },
  input: {
    flex: 1,
    marginLeft: THEME.spacing.s,
    fontSize: THEME.fontSize.m,
    color: THEME.colors.text,
  },
  tabsContainer: {
    paddingVertical: THEME.spacing.s,
    borderBottomWidth: 1,
    borderBottomColor: THEME.colors.surface,
  },
  tab: {
    paddingHorizontal: THEME.spacing.l,
    paddingVertical: THEME.spacing.s,
    marginHorizontal: THEME.spacing.xs,
    borderRadius: THEME.borderRadius.xl,
    backgroundColor: THEME.colors.surface,
  },
  activeTab: {
    backgroundColor: THEME.colors.primary,
  },
  tabText: {
    color: THEME.colors.text,
    fontWeight: '500',
  },
  activeTabText: {
    color: '#FFF',
  },
  centerContent: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  recentContainer: {
    padding: THEME.spacing.l,
  },
  recentHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: THEME.spacing.m,
  },
  sectionTitle: {
    fontSize: THEME.fontSize.m,
    fontWeight: 'bold',
    color: THEME.colors.text,
  },
  clearButton: {
    color: THEME.colors.primary,
    fontSize: THEME.fontSize.s,
  },
  recentItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: THEME.spacing.s,
  },
  recentText: {
    flex: 1,
    marginLeft: THEME.spacing.m,
    fontSize: THEME.fontSize.m,
    color: THEME.colors.text,
  },
  resultsList: {
    padding: THEME.spacing.m,
  },
  resultItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: THEME.spacing.m,
    borderBottomWidth: 1,
    borderBottomColor: THEME.colors.surface,
  },
  resultIconContainer: {
    marginRight: THEME.spacing.m,
  },
  resultImage: {
    width: 40,
    height: 40,
    borderRadius: 20,
  },
  resultIconPlaceholder: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: THEME.colors.surface,
    justifyContent: 'center',
    alignItems: 'center',
  },
  resultTextContainer: {
    flex: 1,
  },
  resultTitle: {
    fontSize: THEME.fontSize.m,
    fontWeight: '600',
    color: THEME.colors.text,
  },
  resultSubtitle: {
    fontSize: THEME.fontSize.s,
    color: THEME.colors.textSecondary,
  },
  emptyText: {
    color: THEME.colors.textSecondary,
    fontSize: THEME.fontSize.m,
  },
});
