import React, { useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  FlatList,
  Linking,
  SafeAreaView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import {
  getActiveMissions,
  getMissionDetails,
  getNotifications,
  login,
  logout,
  setToken,
} from './src/api';

function LoginScreen({ onLogin }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleLogin = async () => {
    setLoading(true);
    setError('');
    try {
      const data = await login(email, password, 'steg-mobile-tech');
      setToken(data.token);
      onLogin(data.user);
    } catch (e) {
      setError(e.message || 'Login failed');
    } finally {
      setLoading(false);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.card}>
        <Text style={styles.title}>STEG Technician</Text>
        <Text style={styles.subtitle}>Mobile field access</Text>

        <TextInput
          style={styles.input}
          placeholder="Email"
          autoCapitalize="none"
          keyboardType="email-address"
          value={email}
          onChangeText={setEmail}
        />
        <TextInput
          style={styles.input}
          placeholder="Password"
          secureTextEntry
          value={password}
          onChangeText={setPassword}
        />

        {error ? <Text style={styles.error}>{error}</Text> : null}

        <TouchableOpacity style={styles.button} onPress={handleLogin} disabled={loading}>
          <Text style={styles.buttonText}>{loading ? 'Signing in...' : 'Login'}</Text>
        </TouchableOpacity>
      </View>
    </SafeAreaView>
  );
}

function MissionItem({ mission, onOpen }) {
  return (
    <TouchableOpacity style={styles.missionItem} onPress={() => onOpen(mission.id)}>
      <View style={{ flex: 1 }}>
        <Text style={styles.missionRef}>{mission.reference || `Mission #${mission.id}`}</Text>
        <Text style={styles.missionMeta}>{mission.type} • {mission.priority}</Text>
        <Text style={styles.missionMeta}>Status: {mission.status}</Text>
      </View>
      <Text style={styles.link}>Open</Text>
    </TouchableOpacity>
  );
}

function MissionDetails({ mission, onBack }) {
  const mapsUrl = mission?.location?.maps_url;

  return (
    <View style={styles.card}>
      <TouchableOpacity onPress={onBack}>
        <Text style={styles.link}>← Back</Text>
      </TouchableOpacity>
      <Text style={styles.title}>{mission.reference || `Mission #${mission.id}`}</Text>
      <Text style={styles.missionMeta}>Type: {mission.type}</Text>
      <Text style={styles.missionMeta}>Priority: {mission.priority}</Text>
      <Text style={styles.missionMeta}>Status: {mission.status}</Text>
      <Text style={styles.missionMeta}>Address: {mission.location?.address || 'N/A'}</Text>
      <Text style={styles.missionMeta}>Description: {mission.description || 'N/A'}</Text>

      <TouchableOpacity
        style={[styles.button, { marginTop: 12 }]}
        onPress={() => mapsUrl && Linking.openURL(mapsUrl)}
        disabled={!mapsUrl}
      >
        <Text style={styles.buttonText}>{mapsUrl ? 'Open in Google Maps' : 'Location unavailable'}</Text>
      </TouchableOpacity>
    </View>
  );
}

function HomeScreen({ user, onLogout }) {
  const [missions, setMissions] = useState([]);
  const [notifications, setNotifications] = useState([]);
  const [selectedMission, setSelectedMission] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const latestNotification = useMemo(() => notifications[0], [notifications]);

  const refresh = async () => {
    setError('');
    try {
      const [missionData, notifData] = await Promise.all([
        getActiveMissions(),
        getNotifications(),
      ]);
      setMissions(missionData.missions || []);
      setNotifications(notifData.notifications || []);
    } catch (e) {
      setError(e.message || 'Unable to fetch data');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    refresh();
    const id = setInterval(refresh, 30000);
    return () => clearInterval(id);
  }, []);

  const openMission = async (missionId) => {
    try {
      const data = await getMissionDetails(missionId);
      setSelectedMission(data.mission);
    } catch (e) {
      setError(e.message || 'Unable to open mission');
    }
  };

  const handleLogout = async () => {
    try {
      await logout();
    } catch (e) {
      // ignore logout API errors
    }
    setToken(null);
    onLogout();
  };

  if (selectedMission) {
    return (
      <SafeAreaView style={styles.container}>
        <MissionDetails mission={selectedMission} onBack={() => setSelectedMission(null)} />
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.headerRow}>
        <View>
          <Text style={styles.title}>Hello {user?.name}</Text>
          <Text style={styles.subtitle}>Active missions: {missions.length}</Text>
        </View>
        <TouchableOpacity onPress={handleLogout}>
          <Text style={styles.link}>Logout</Text>
        </TouchableOpacity>
      </View>

      {latestNotification ? (
        <View style={styles.notificationCard}>
          <Text style={styles.notificationTitle}>New assignment</Text>
          <Text style={styles.notificationText}>{latestNotification.message}</Text>
        </View>
      ) : null}

      {loading ? <ActivityIndicator style={{ marginTop: 20 }} /> : null}
      {error ? <Text style={styles.error}>{error}</Text> : null}

      <FlatList
        data={missions}
        keyExtractor={(item) => String(item.id)}
        renderItem={({ item }) => <MissionItem mission={item} onOpen={openMission} />}
        refreshing={loading}
        onRefresh={refresh}
        contentContainerStyle={{ paddingBottom: 24 }}
      />
    </SafeAreaView>
  );
}

export default function App() {
  const [user, setUser] = useState(null);

  if (!user) {
    return <LoginScreen onLogin={setUser} />;
  }

  return <HomeScreen user={user} onLogout={() => setUser(null)} />;
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f1f5f9',
    padding: 16,
  },
  card: {
    backgroundColor: 'white',
    borderRadius: 16,
    padding: 16,
    marginTop: 8,
  },
  title: {
    fontSize: 20,
    fontWeight: '700',
    color: '#0f172a',
  },
  subtitle: {
    fontSize: 12,
    color: '#475569',
    marginBottom: 12,
  },
  input: {
    borderWidth: 1,
    borderColor: '#cbd5e1',
    borderRadius: 12,
    paddingHorizontal: 12,
    paddingVertical: 10,
    marginBottom: 10,
    backgroundColor: '#fff',
  },
  button: {
    backgroundColor: '#0f172a',
    borderRadius: 12,
    paddingVertical: 12,
    alignItems: 'center',
  },
  buttonText: {
    color: 'white',
    fontWeight: '700',
  },
  link: {
    color: '#2563eb',
    fontWeight: '600',
  },
  error: {
    color: '#dc2626',
    marginBottom: 8,
  },
  headerRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 12,
  },
  missionItem: {
    backgroundColor: 'white',
    borderRadius: 14,
    padding: 12,
    marginBottom: 10,
    flexDirection: 'row',
    alignItems: 'center',
  },
  missionRef: {
    fontWeight: '700',
    color: '#0f172a',
  },
  missionMeta: {
    color: '#334155',
    fontSize: 12,
    marginTop: 2,
  },
  notificationCard: {
    backgroundColor: '#dbeafe',
    borderRadius: 12,
    padding: 12,
    marginBottom: 10,
    borderWidth: 1,
    borderColor: '#93c5fd',
  },
  notificationTitle: {
    fontWeight: '700',
    color: '#1e3a8a',
    marginBottom: 4,
  },
  notificationText: {
    color: '#1e40af',
  },
});
