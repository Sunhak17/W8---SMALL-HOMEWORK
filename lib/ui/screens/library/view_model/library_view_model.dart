import 'package:flutter/material.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../states/player_state.dart';
import '../../../../model/songs/song.dart';

enum AsyncStatus { loading, success, error }

class AsyncValue<T> {
  final T? value;
  final String? error;
  final AsyncStatus status;

  AsyncValue({
    this.value, 
    this.error, 
    this.status = AsyncStatus.loading
  });
}

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final PlayerState playerState;
  
  AsyncValue<List<Song>?> _songs = AsyncValue(status: AsyncStatus.loading);

  LibraryViewModel({required this.songRepository, required this.playerState}) {
    playerState.addListener(notifyListeners);

    // init
    _init();
  }

  List<Song> get songs => _songs.value?? [];
  bool get isLoading => _songs.status == AsyncStatus.loading;
  String? get error => _songs.error;

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() async {
    // 1 - Fetch songs
    try {
      final songs = await songRepository.fetchSongs();
      _songs = AsyncValue<List<Song>?>(value: songs, status: AsyncStatus.success);
    } catch (error) {
      _songs = AsyncValue<List<Song>?>(error: error.toString(), status: AsyncStatus.error );
    }

    // 2 - notify listeners
    notifyListeners();
  }

  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) async{
    try{
      final fetchSong = await songRepository.fetchSongById(song.id);
      if(fetchSong != null){
        playerState.start(song);
      }
    }catch(error){
      print("Error fetching song by id: $error");
    }
  } 
  void stop(Song song) => playerState.stop();
}
