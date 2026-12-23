// the microphone test for a person logs how much GameMaker delivers (buffer_read sees zeros in the iOS runner's recording buffers: whisper reads them itself)
if (global.autotest_mic && async_load[? "buffer_id"] != undefined)
{
    global.mic_events++;
    global.mic_bytes += async_load[? "data_len"];
}
if (global.microphone != undefined) global.microphone.audio_event();
