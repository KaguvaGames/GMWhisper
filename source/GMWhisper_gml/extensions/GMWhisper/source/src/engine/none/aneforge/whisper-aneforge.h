// whisper.cpp asks for this header always, although the encoder behind it is an experiment for developers of whisper.cpp
// (private Apple frameworks). GMWhisper doesn't have it: these take its place
#pragma once
struct whisper_aneforge_context;
static inline whisper_aneforge_context* whisper_aneforge_init(const char*) { return nullptr; }
static inline void whisper_aneforge_free(whisper_aneforge_context*) {}
template<class... T> static inline int whisper_aneforge_encode(T...) { return -1; }
