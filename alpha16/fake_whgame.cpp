// Stand-in for the game module used only by test_win_host. Zero-filled image.
extern "C" {
__declspec(dllexport) volatile char fake_image[0x5600000];
}
