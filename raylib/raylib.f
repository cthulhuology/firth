\ Raylib C bindings for the Firth FFI.
\ Each wrapper resolves libraylib.so in the current process.

library raylib raylib.dll libraylib.so

\ Window-related Module

\ Initialize window and OpenGL context : int width, int height, const char *title
function: InitWindow ( i i a -- )


\ Close window and unload OpenGL context : void
function: CloseWindow ( -- )


\ Check if application should close (KEY_ESCAPE pressed or windows close icon clicked) : void
function: WindowShouldClose ( -- i )


\ Check if window has been initialized successfully : void
function: IsWindowReady ( -- i )


\ Check if window is currently fullscreen : void
function: IsWindowFullscreen ( -- i )


\ Check if window is currently hidden : void
function: IsWindowHidden ( -- i )


\ Check if window is currently minimized : void
function: IsWindowMinimized ( -- i )


\ Check if window is currently maximized : void
function: IsWindowMaximized ( -- i )


\ Check if window is currently focused : void
function: IsWindowFocused ( -- i )


\ Check if window has been resized last frame : void
function: IsWindowResized ( -- i )


\ Check if one specific window flag is enabled : unsigned int flag
function: IsWindowState ( u -- i )


\ Set window configuration state using flags : unsigned int flags
function: SetWindowState ( u -- )


\ Clear window configuration state flags : unsigned int flags
function: ClearWindowState ( u -- )


\ Toggle window state: fullscreen/windowed, resizes monitor to match window resolution : void
function: ToggleFullscreen ( -- )


\ Toggle window state: borderless windowed, resizes window to match monitor resolution : void
function: ToggleBorderlessWindowed ( -- )


\ Set window state: maximized, if resizable : void
function: MaximizeWindow ( -- )


\ Set window state: minimized, if resizable : void
function: MinimizeWindow ( -- )


\ Set window state: not minimized/maximized : void
function: RestoreWindow ( -- )


\ Set icon for window (single image, RGBA 32bit) : Image image
function: SetWindowIcon ( {24} -- )


\ Set icon for window (multiple images, RGBA 32bit) : Image *images, int count
function: SetWindowIcons ( a i -- )


\ Set title for window : const char *title
function: SetWindowTitle ( a -- )


\ Set window position on screen : int x, int y
function: SetWindowPosition ( i i -- )


\ Set monitor for the current window : int monitor
function: SetWindowMonitor ( i -- )


\ Set window minimum dimensions (for FLAG_WINDOW_RESIZABLE) : int width, int height
function: SetWindowMinSize ( i i -- )


\ Set window maximum dimensions (for FLAG_WINDOW_RESIZABLE) : int width, int height
function: SetWindowMaxSize ( i i -- )


\ Set window dimensions : int width, int height
function: SetWindowSize ( i i -- )


\ Set window opacity [0.0f..1.0f] : float opacity
function: SetWindowOpacity ( %f -- )


\ Set window focused : void
function: SetWindowFocused ( -- )


\ Get native window handle : void
function: GetWindowHandle ( -- a )


\ Get current screen width : void
function: GetScreenWidth ( -- i )


\ Get current screen height : void
function: GetScreenHeight ( -- i )


\ Get current render width (it considers HiDPI) : void
function: GetRenderWidth ( -- i )


\ Get current render height (it considers HiDPI) : void
function: GetRenderHeight ( -- i )


\ Get number of connected monitors : void
function: GetMonitorCount ( -- i )


\ Get current monitor where window is placed : void
function: GetCurrentMonitor ( -- i )


\ Get specified monitor position : int monitor
function: GetMonitorPosition ( i -- {%8} )


\ Get specified monitor width (current video mode used by monitor) : int monitor
function: GetMonitorWidth ( i -- i )


\ Get specified monitor height (current video mode used by monitor) : int monitor
function: GetMonitorHeight ( i -- i )


\ Get specified monitor physical width in millimetres : int monitor
function: GetMonitorPhysicalWidth ( i -- i )


\ Get specified monitor physical height in millimetres : int monitor
function: GetMonitorPhysicalHeight ( i -- i )


\ Get specified monitor refresh rate : int monitor
function: GetMonitorRefreshRate ( i -- i )


\ Get window position XY on monitor : void
function: GetWindowPosition ( -- {%8} )


\ Get window scale DPI factor : void
function: GetWindowScaleDPI ( -- {%8} )


\ Get the human-readable, UTF-8 encoded name of the specified monitor : int monitor
function: GetMonitorName ( i -- a )


\ Set clipboard text content : const char *text
function: SetClipboardText ( a -- )


\ Get clipboard text content : void
function: GetClipboardText ( -- a )


\ Get clipboard image content : void
function: GetClipboardImage ( -- {24} )


\ Enable waiting for events on EndDrawing(), no automatic event polling : void
function: EnableEventWaiting ( -- )


\ Disable waiting for events on EndDrawing(), automatic events polling : void
function: DisableEventWaiting ( -- )

\ Cursor-related Module

\ Shows cursor : void
function: ShowCursor ( -- )


\ Hides cursor : void
function: HideCursor ( -- )


\ Check if cursor is not visible : void
function: IsCursorHidden ( -- i )


\ Enables cursor (unlock cursor) : void
function: EnableCursor ( -- )


\ Disables cursor (lock cursor) : void
function: DisableCursor ( -- )


\ Check if cursor is on the screen : void
function: IsCursorOnScreen ( -- i )

\ Drawing-related Module

\ Set background color (framebuffer clear color) : Color color
function: ClearBackground ( u -- )


\ Setup canvas (framebuffer) to start drawing : void
function: BeginDrawing ( -- )


\ End canvas drawing and swap buffers (double buffering) : void
function: EndDrawing ( -- )


\ Begin 2D mode with custom camera (2D) : Camera2D camera
function: BeginMode2D ( {24} -- )


\ Ends 2D mode with custom camera : void
function: EndMode2D ( -- )


\ Begin 3D mode with custom camera (3D) : Camera3D camera
function: BeginMode3D ( {44} -- )


\ Ends 3D mode and returns to default 2D orthographic mode : void
function: EndMode3D ( -- )


\ Begin drawing to render texture : RenderTexture2D target
function: BeginTextureMode ( {44} -- )


\ Ends drawing to render texture : void
function: EndTextureMode ( -- )


\ Begin custom shader drawing : Shader shader
function: BeginShaderMode ( {16} -- )


\ End custom shader drawing (use default shader) : void
function: EndShaderMode ( -- )


\ Begin blending mode (alpha, additive, multiplied, subtract, custom) : int mode
function: BeginBlendMode ( i -- )


\ End blending mode (reset to default: alpha blending) : void
function: EndBlendMode ( -- )


\ Begin scissor mode (define screen area for following drawing) : int x, int y, int width, int height
function: BeginScissorMode ( i i i i -- )


\ End scissor mode : void
function: EndScissorMode ( -- )


\ Begin stereo rendering (requires VR simulator) : VrStereoConfig config
function: BeginVrStereoMode ( {304} -- )


\ End stereo rendering (requires VR simulator) : void
function: EndVrStereoMode ( -- )

\ VR stereo config Module for VR simulator

\ Load VR stereo config for VR simulator device parameters : VrDeviceInfo device
function: LoadVrStereoConfig ( {60} -- {304} )


\ Unload VR stereo config : VrStereoConfig config
function: UnloadVrStereoConfig ( {304} -- )

\ Shader management Module

\ Load shader from files and bind default locations : const char *vsFileName, const char *fsFileName
function: LoadShader ( a a -- {16} )


\ Load shader from code strings and bind default locations : const char *vsCode, const char *fsCode
function: LoadShaderFromMemory ( a a -- {16} )


\ Check if a shader is valid (loaded on GPU) : Shader shader
function: IsShaderValid ( {16} -- i )


\ Get shader uniform location : Shader shader, const char *uniformName
function: GetShaderLocation ( {16} a -- i )


\ Get shader attribute location : Shader shader, const char *attribName
function: GetShaderLocationAttrib ( {16} a -- i )


\ Set shader uniform value : Shader shader, int locIndex, const void *value, int uniformType
function: SetShaderValue ( {16} i a i -- )


\ Set shader uniform value vector : Shader shader, int locIndex, const void *value, int uniformType, int count
function: SetShaderValueV ( {16} i a i i -- )


\ Set shader uniform value (matrix 4x4) : Shader shader, int locIndex, Matrix mat
function: SetShaderValueMatrix ( {16} i {64} -- )


\ Set shader uniform value for texture (sampler2d) : Shader shader, int locIndex, Texture2D texture
function: SetShaderValueTexture ( {16} i {20} -- )


\ Unload shader from GPU memory (VRAM) : Shader shader
function: UnloadShader ( {16} -- )

\ Screen-space-related Module

\ Get a ray trace from screen position (i.e mouse) : Vector2 position, Camera camera
function: GetScreenToWorldRay ( {%8} {44} -- {24} )


\ Get a ray trace from screen position (i.e mouse) in a viewport : Vector2 position, Camera camera, int width, int height
function: GetScreenToWorldRayEx ( {%8} {44} i i -- {24} )


\ Get the screen space position for a 3d world space position : Vector3 position, Camera camera
function: GetWorldToScreen ( {%12} {44} -- {%8} )


\ Get size position for a 3d world space position : Vector3 position, Camera camera, int width, int height
function: GetWorldToScreenEx ( {%12} {44} i i -- {%8} )


\ Get the screen space position for a 2d camera world space position : Vector2 position, Camera2D camera
function: GetWorldToScreen2D ( {%8} {24} -- {%8} )


\ Get the world space position for a 2d camera screen space position : Vector2 position, Camera2D camera
function: GetScreenToWorld2D ( {%8} {24} -- {%8} )


\ Get camera transform matrix (view matrix) : Camera camera
function: GetCameraMatrix ( {44} -- {64} )


\ Get camera 2d transform matrix : Camera2D camera
function: GetCameraMatrix2D ( {24} -- {64} )

\ Timing-related Module

\ Set target FPS (maximum) : int fps
function: SetTargetFPS ( i -- )


\ Get time in seconds for last frame drawn (delta time) : void
function: GetFrameTime ( -- %f )


\ Get elapsed time in seconds since InitWindow() : void
function: GetTime ( -- %%d )


\ Get current FPS : void
function: GetFPS ( -- i )

\ Custom frame control Module
\ NOTE: Those Module are intended for advanced users that want full control over the frame processing

\ Swap back buffer with front buffer (screen drawing) : void
function: SwapScreenBuffer ( -- )


\ Register all input events : void
function: PollInputEvents ( -- )


\ Wait for some time (halt program execution) : double seconds
function: WaitTime ( %%d -- )

\ Random values generation Module

\ Set the seed for the random number generator : unsigned int seed
function: SetRandomSeed ( u -- )


\ Get a random value between min and max (both included) : int min, int max
function: GetRandomValue ( i i -- i )


\ Load random values sequence, no values repeated : unsigned int count, int min, int max
function: LoadRandomSequence ( u i i -- a )


\ Unload random values sequence : int *sequence
function: UnloadRandomSequence ( a -- )

\ Misc. Module

\ Takes a screenshot of current screen (filename extension defines format) : const char *fileName
function: TakeScreenshot ( a -- )


\ Setup init configuration flags (view FLAGS) : unsigned int flags
function: SetConfigFlags ( u -- )


\ Open URL with default system browser (if available) : const char *url
function: OpenURL ( a -- )

\ NOTE: Following Module implemented in module [utils]

\ Show trace log messages (LOG_DEBUG, LOG_INFO, LOG_WARNING, LOG_ERROR...) : int logLevel, const char *text, ...
function: TraceLog ( i a -- )


\ Set the current threshold (minimum) log level : int logLevel
function: SetTraceLogLevel ( i -- )


\ Internal memory allocator : unsigned int size
function: MemAlloc ( u -- a )


\ Internal memory reallocator : void *ptr, unsigned int size
function: MemRealloc ( a u -- a )


\ Internal memory free : void *ptr
function: MemFree ( a -- )


\ Set custom trace log : TraceLogCallback callback
function: SetTraceLogCallback ( a -- )


\ Set custom file binary data loader : LoadFileDataCallback callback
function: SetLoadFileDataCallback ( a -- )


\ Set custom file binary data saver : SaveFileDataCallback callback
function: SetSaveFileDataCallback ( a -- )


\ Set custom file text data loader : LoadFileTextCallback callback
function: SetLoadFileTextCallback ( a -- )


\ Set custom file text data saver : SaveFileTextCallback callback
function: SetSaveFileTextCallback ( a -- )

\ Files management Module

\ Load file data as byte array (read) : const char *fileName, int *dataSize
function: LoadFileData ( a a -- a )


\ Unload file data allocated by LoadFileData() : unsigned char *data
function: UnloadFileData ( a -- )


\ Save data to file from byte array (write), returns true on success : const char *fileName, void *data, int dataSize
function: SaveFileData ( a a i -- i )


\ Export data to code (.h), returns true on success : const unsigned char *data, int dataSize, const char *fileName
function: ExportDataAsCode ( a i a -- i )


\ Load text data from file (read), returns a '\0' terminated string : const char *fileName
function: LoadFileText ( a -- a )


\ Unload file text data allocated by LoadFileText() : char *text
function: UnloadFileText ( a -- )


\ Save text data to file (write), string must be '\0' terminated, returns true on success : const char *fileName, char *text
function: SaveFileText ( a a -- i )

\ File system Module

\ Check if file exists : const char *fileName
function: FileExists ( a -- i )


\ Check if a directory path exists : const char *dirPath
function: DirectoryExists ( a -- i )


\ Check file extension (including point: .png, .wav) : const char *fileName, const char *ext
function: IsFileExtension ( a a -- i )


\ Get file length in bytes (NOTE: GetFileSize() conflicts with windows.h) : const char *fileName
function: GetFileLength ( a -- i )


\ Get pointer to extension for a filename string (includes dot: '.png') : const char *fileName
function: GetFileExtension ( a -- a )


\ Get pointer to filename for a path string : const char *filePath
function: GetFileName ( a -- a )


\ Get filename string without extension (uses static string) : const char *filePath
function: GetFileNameWithoutExt ( a -- a )


\ Get full path for a given fileName with path (uses static string) : const char *filePath
function: GetDirectoryPath ( a -- a )


\ Get previous directory path for a given path (uses static string) : const char *dirPath
function: GetPrevDirectoryPath ( a -- a )


\ Get current working directory (uses static string) : void
function: GetWorkingDirectory ( -- a )


\ Get the directory of the running application (uses static string) : void
function: GetApplicationDirectory ( -- a )


\ Create directories (including full path requested), returns 0 on success : const char *dirPath
function: MakeDirectory ( a -- i )


\ Change working directory, return true on success : const char *dir
function: ChangeDirectory ( a -- i )


\ Check if a given path is a file or a directory : const char *path
function: IsPathFile ( a -- i )


\ Check if fileName is valid for the platform/OS : const char *fileName
function: IsFileNameValid ( a -- i )


\ Load directory filepaths : const char *dirPath
function: LoadDirectoryFiles ( a -- {16} )


\ Load directory filepaths with extension filtering and recursive directory scan. Use 'DIR' in the filter string to include directories in the result : const char *basePath, const ch
function: LoadDirectoryFilesEx ( a a i -- {16} )


\ Unload filepaths : FilePathList files
function: UnloadDirectoryFiles ( {16} -- )


\ Check if a file has been dropped into window : void
function: IsFileDropped ( -- i )


\ Load dropped filepaths : void
function: LoadDroppedFiles ( -- {16} )


\ Unload dropped filepaths : FilePathList files
function: UnloadDroppedFiles ( {16} -- )


\ Get file modification time (last write time) : const char *fileName
function: GetFileModTime ( a -- a )


\ Compress data (DEFLATE algorithm), memory must be MemFree() : const unsigned char *data, int dataSize, int *compDataSize
function: CompressData ( a i a -- a )


\ Decompress data (DEFLATE algorithm), memory must be MemFree() : const unsigned char *compData, int compDataSize, int *dataSize
function: DecompressData ( a i a -- a )


\ Encode data to Base64 string, memory must be MemFree() : const unsigned char *data, int dataSize, int *outputSize
function: EncodeDataBase64 ( a i a -- a )


\ Decode Base64 string data, memory must be MemFree() : const unsigned char *data, int *outputSize
function: DecodeDataBase64 ( a a -- a )


\ Compute CRC32 hash code : unsigned char *data, int dataSize
function: ComputeCRC32 ( a i -- u )


\ Compute MD5 hash code, returns static int[4] (16 bytes) : unsigned char *data, int dataSize
function: ComputeMD5 ( a i -- a )


\ Compute SHA1 hash code, returns static int[5] (20 bytes) : unsigned char *data, int dataSize
function: ComputeSHA1 ( a i -- a )


\ Load automation events list from file, NULL for empty list, capacity = MAX_AUTOMATION_EVENTS : const char *fileName
function: LoadAutomationEventList ( a -- {16} )


\ Unload automation events list from file : AutomationEventList list
function: UnloadAutomationEventList ( {16} -- )


\ Export automation events list as text file : AutomationEventList list, const char *fileName
function: ExportAutomationEventList ( {16} a -- i )


\ Set automation event list to record to : AutomationEventList *list
function: SetAutomationEventList ( a -- )


\ Set automation event internal base frame to start recording : int frame
function: SetAutomationEventBaseFrame ( i -- )


\ Start recording automation events (AutomationEventList must be set) : void
function: StartAutomationEventRecording ( -- )


\ Stop recording automation events : void
function: StopAutomationEventRecording ( -- )


\ Play a recorded automation event : AutomationEvent event
function: PlayAutomationEvent ( {24} -- )

\ Input-related Module: keyboard

\ Check if a key has been pressed once : int key
function: IsKeyPressed ( i -- i )


\ Check if a key has been pressed again : int key
function: IsKeyPressedRepeat ( i -- i )


\ Check if a key is being pressed : int key
function: IsKeyDown ( i -- i )


\ Check if a key has been released once : int key
function: IsKeyReleased ( i -- i )


\ Check if a key is NOT being pressed : int key
function: IsKeyUp ( i -- i )


\ Get key pressed (keycode), call it multiple times for keys queued, returns 0 when the queue is empty : void
function: GetKeyPressed ( -- i )


\ Get char pressed (unicode), call it multiple times for chars queued, returns 0 when the queue is empty : void
function: GetCharPressed ( -- i )


\ Set a custom key to exit program (default is ESC) : int key
function: SetExitKey ( i -- )

\ Input-related Module: gamepads

\ Check if a gamepad is available : int gamepad
function: IsGamepadAvailable ( i -- i )


\ Get gamepad internal name id : int gamepad
function: GetGamepadName ( i -- a )


\ Check if a gamepad button has been pressed once : int gamepad, int button
function: IsGamepadButtonPressed ( i i -- i )


\ Check if a gamepad button is being pressed : int gamepad, int button
function: IsGamepadButtonDown ( i i -- i )


\ Check if a gamepad button has been released once : int gamepad, int button
function: IsGamepadButtonReleased ( i i -- i )


\ Check if a gamepad button is NOT being pressed : int gamepad, int button
function: IsGamepadButtonUp ( i i -- i )


\ Get the last gamepad button pressed : void
function: GetGamepadButtonPressed ( -- i )


\ Get gamepad axis count for a gamepad : int gamepad
function: GetGamepadAxisCount ( i -- i )


\ Get axis movement value for a gamepad axis : int gamepad, int axis
function: GetGamepadAxisMovement ( i i -- %f )


\ Set internal gamepad mappings (SDL_GameControllerDB) : const char *mappings
function: SetGamepadMappings ( a -- i )


\ Set gamepad vibration for both motors (duration in seconds) : int gamepad, float leftMotor, float rightMotor, float duration
function: SetGamepadVibration ( i %f %f %f -- )

\ Input-related Module: mouse

\ Check if a mouse button has been pressed once : int button
function: IsMouseButtonPressed ( i -- i )


\ Check if a mouse button is being pressed : int button
function: IsMouseButtonDown ( i -- i )


\ Check if a mouse button has been released once : int button
function: IsMouseButtonReleased ( i -- i )


\ Check if a mouse button is NOT being pressed : int button
function: IsMouseButtonUp ( i -- i )


\ Get mouse position X : void
function: GetMouseX ( -- i )


\ Get mouse position Y : void
function: GetMouseY ( -- i )


\ Get mouse position XY : void
function: GetMousePosition ( -- {%8} )


\ Get mouse delta between frames : void
function: GetMouseDelta ( -- {%8} )


\ Set mouse position XY : int x, int y
function: SetMousePosition ( i i -- )


\ Set mouse offset : int offsetX, int offsetY
function: SetMouseOffset ( i i -- )


\ Set mouse scaling : float scaleX, float scaleY
function: SetMouseScale ( %f %f -- )


\ Get mouse wheel movement for X or Y, whichever is larger : void
function: GetMouseWheelMove ( -- %f )


\ Get mouse wheel movement for both X and Y : void
function: GetMouseWheelMoveV ( -- {%8} )


\ Set mouse cursor : int cursor
function: SetMouseCursor ( i -- )

\ Input-related Module: touch

\ Get touch position X for touch point 0 (relative to screen size) : void
function: GetTouchX ( -- i )


\ Get touch position Y for touch point 0 (relative to screen size) : void
function: GetTouchY ( -- i )


\ Get touch position XY for a touch point index (relative to screen size) : int index
function: GetTouchPosition ( i -- {%8} )


\ Get touch point identifier for given index : int index
function: GetTouchPointId ( i -- i )


\ Get number of touch points : void
function: GetTouchPointCount ( -- i )


\ Enable a set of gestures using flags : unsigned int flags
function: SetGesturesEnabled ( u -- )


\ Check if a gesture have been detected : unsigned int gesture
function: IsGestureDetected ( u -- i )


\ Get latest detected gesture : void
function: GetGestureDetected ( -- i )


\ Get gesture hold time in seconds : void
function: GetGestureHoldDuration ( -- %f )


\ Get gesture drag vector : void
function: GetGestureDragVector ( -- {%8} )


\ Get gesture drag angle : void
function: GetGestureDragAngle ( -- %f )


\ Get gesture pinch delta : void
function: GetGesturePinchVector ( -- {%8} )


\ Get gesture pinch angle : void
function: GetGesturePinchAngle ( -- %f )


\ Update camera position for selected mode : Camera *camera, int mode
function: UpdateCamera ( a i -- )


\ Update camera movement/rotation : Camera *camera, Vector3 movement, Vector3 rotation, float zoom
function: UpdateCameraPro ( a {%12} {%12} %f -- )


\ Set texture and rectangle to be used on shapes drawing : Texture2D texture, Rectangle source
function: SetShapesTexture ( {20} {%16} -- )


\ Get texture that is used for shapes drawing : void
function: GetShapesTexture ( -- {20} )


\ Get texture source rectangle that is used for shapes drawing : void
function: GetShapesTextureRectangle ( -- {%16} )

\ Basic shapes drawing Module

\ Draw a pixel using geometry [Can be slow, use with care] : int posX, int posY, Color color
function: DrawPixel ( i i u -- )


\ Draw a pixel using geometry (Vector version) [Can be slow, use with care] : Vector2 position, Color color
function: DrawPixelV ( {%8} u -- )


\ Draw a line : int startPosX, int startPosY, int endPosX, int endPosY, Color color
function: DrawLine ( i i i i u -- )


\ Draw a line (using gl lines) : Vector2 startPos, Vector2 endPos, Color color
function: DrawLineV ( {%8} {%8} u -- )


\ Draw a line (using triangles/quads) : Vector2 startPos, Vector2 endPos, float thick, Color color
function: DrawLineEx ( {%8} {%8} %f u -- )


\ Draw lines sequence (using gl lines) : const Vector2 *points, int pointCount, Color color
function: DrawLineStrip ( a i u -- )


\ Draw line segment cubic-bezier in-out interpolation : Vector2 startPos, Vector2 endPos, float thick, Color color
function: DrawLineBezier ( {%8} {%8} %f u -- )


\ Draw a color-filled circle : int centerX, int centerY, float radius, Color color
function: DrawCircle ( i i %f u -- )


\ Draw a piece of a circle : Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color
function: DrawCircleSector ( {%8} %f %f %f i u -- )


\ Draw circle sector outline : Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color
function: DrawCircleSectorLines ( {%8} %f %f %f i u -- )


\ Draw a gradient-filled circle : int centerX, int centerY, float radius, Color inner, Color outer
function: DrawCircleGradient ( i i %f u u -- )


\ Draw a color-filled circle (Vector version) : Vector2 center, float radius, Color color
function: DrawCircleV ( {%8} %f u -- )


\ Draw circle outline : int centerX, int centerY, float radius, Color color
function: DrawCircleLines ( i i %f u -- )


\ Draw circle outline (Vector version) : Vector2 center, float radius, Color color
function: DrawCircleLinesV ( {%8} %f u -- )


\ Draw ellipse : int centerX, int centerY, float radiusH, float radiusV, Color color
function: DrawEllipse ( i i %f %f u -- )


\ Draw ellipse outline : int centerX, int centerY, float radiusH, float radiusV, Color color
function: DrawEllipseLines ( i i %f %f u -- )


\ Draw ring : Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color
function: DrawRing ( {%8} %f %f %f %f i u -- )


\ Draw ring outline : Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color
function: DrawRingLines ( {%8} %f %f %f %f i u -- )


\ Draw a color-filled rectangle : int posX, int posY, int width, int height, Color color
function: DrawRectangle ( i i i i u -- )


\ Draw a color-filled rectangle (Vector version) : Vector2 position, Vector2 size, Color color
function: DrawRectangleV ( {%8} {%8} u -- )


\ Draw a color-filled rectangle : Rectangle rec, Color color
function: DrawRectangleRec ( {%16} u -- )


\ Draw a color-filled rectangle with pro parameters : Rectangle rec, Vector2 origin, float rotation, Color color
function: DrawRectanglePro ( {%16} {%8} %f u -- )


\ Draw a vertical-gradient-filled rectangle : int posX, int posY, int width, int height, Color top, Color bottom
function: DrawRectangleGradientV ( i i i i u u -- )


\ Draw a horizontal-gradient-filled rectangle : int posX, int posY, int width, int height, Color left, Color right
function: DrawRectangleGradientH ( i i i i u u -- )


\ Draw a gradient-filled rectangle with custom vertex colors : Rectangle rec, Color topLeft, Color bottomLeft, Color topRight, Color bottomRight
function: DrawRectangleGradientEx ( {%16} u u u u -- )


\ Draw rectangle outline : int posX, int posY, int width, int height, Color color
function: DrawRectangleLines ( i i i i u -- )


\ Draw rectangle outline with extended parameters : Rectangle rec, float lineThick, Color color
function: DrawRectangleLinesEx ( {%16} %f u -- )


\ Draw rectangle with rounded edges : Rectangle rec, float roundness, int segments, Color color
function: DrawRectangleRounded ( {%16} %f i u -- )


\ Draw rectangle lines with rounded edges : Rectangle rec, float roundness, int segments, Color color
function: DrawRectangleRoundedLines ( {%16} %f i u -- )


\ Draw rectangle with rounded edges outline : Rectangle rec, float roundness, int segments, float lineThick, Color color
function: DrawRectangleRoundedLinesEx ( {%16} %f i %f u -- )


\ Draw a color-filled triangle (vertex in counter-clockwise order!) : Vector2 v1, Vector2 v2, Vector2 v3, Color color
function: DrawTriangle ( {%8} {%8} {%8} u -- )


\ Draw triangle outline (vertex in counter-clockwise order!) : Vector2 v1, Vector2 v2, Vector2 v3, Color color
function: DrawTriangleLines ( {%8} {%8} {%8} u -- )


\ Draw a triangle fan defined by points (first vertex is the center) : const Vector2 *points, int pointCount, Color color
function: DrawTriangleFan ( a i u -- )


\ Draw a triangle strip defined by points : const Vector2 *points, int pointCount, Color color
function: DrawTriangleStrip ( a i u -- )


\ Draw a regular polygon (Vector version) : Vector2 center, int sides, float radius, float rotation, Color color
function: DrawPoly ( {%8} i %f %f u -- )


\ Draw a polygon outline of n sides : Vector2 center, int sides, float radius, float rotation, Color color
function: DrawPolyLines ( {%8} i %f %f u -- )


\ Draw a polygon outline of n sides with extended parameters : Vector2 center, int sides, float radius, float rotation, float lineThick, Color color
function: DrawPolyLinesEx ( {%8} i %f %f %f u -- )

\ Splines drawing Module

\ Draw spline: Linear, minimum 2 points : const Vector2 *points, int pointCount, float thick, Color color
function: DrawSplineLinear ( a i %f u -- )


\ Draw spline: B-Spline, minimum 4 points : const Vector2 *points, int pointCount, float thick, Color color
function: DrawSplineBasis ( a i %f u -- )


\ Draw spline: Catmull-Rom, minimum 4 points : const Vector2 *points, int pointCount, float thick, Color color
function: DrawSplineCatmullRom ( a i %f u -- )


\ Draw spline: Quadratic Bezier, minimum 3 points (1 control point): [p1, c2, p3, c4...] : const Vector2 *points, int pointCount, float thick, Color color
function: DrawSplineBezierQuadratic ( a i %f u -- )


\ Draw spline: Cubic Bezier, minimum 4 points (2 control points): [p1, c2, c3, p4, c5, c6...] : const Vector2 *points, int pointCount, float thick, Color color
function: DrawSplineBezierCubic ( a i %f u -- )


\ Draw spline segment: Linear, 2 points : Vector2 p1, Vector2 p2, float thick, Color color
function: DrawSplineSegmentLinear ( {%8} {%8} %f u -- )


\ Draw spline segment: B-Spline, 4 points : Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color
function: DrawSplineSegmentBasis ( {%8} {%8} {%8} {%8} %f u -- )


\ Draw spline segment: Catmull-Rom, 4 points : Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color
function: DrawSplineSegmentCatmullRom ( {%8} {%8} {%8} {%8} %f u -- )


\ Draw spline segment: Quadratic Bezier, 2 points, 1 control point : Vector2 p1, Vector2 c2, Vector2 p3, float thick, Color color
function: DrawSplineSegmentBezierQuadratic ( {%8} {%8} {%8} %f u -- )


\ Draw spline segment: Cubic Bezier, 2 points, 2 control points : Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float thick, Color color
function: DrawSplineSegmentBezierCubic ( {%8} {%8} {%8} {%8} %f u -- )

\ Spline segment point evaluation Module, for a given t [0.0f .. 1.0f]

\ Get (evaluate) spline point: Linear : Vector2 startPos, Vector2 endPos, float t
function: GetSplinePointLinear ( {%8} {%8} %f -- {%8} )


\ Get (evaluate) spline point: B-Spline : Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t
function: GetSplinePointBasis ( {%8} {%8} {%8} {%8} %f -- {%8} )


\ Get (evaluate) spline point: Catmull-Rom : Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t
function: GetSplinePointCatmullRom ( {%8} {%8} {%8} {%8} %f -- {%8} )


\ Get (evaluate) spline point: Quadratic Bezier : Vector2 p1, Vector2 c2, Vector2 p3, float t
function: GetSplinePointBezierQuad ( {%8} {%8} {%8} %f -- {%8} )


\ Get (evaluate) spline point: Cubic Bezier : Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float t
function: GetSplinePointBezierCubic ( {%8} {%8} {%8} {%8} %f -- {%8} )

\ Basic shapes collision detection Module

\ Check collision between two rectangles : Rectangle rec1, Rectangle rec2
function: CheckCollisionRecs ( {%16} {%16} -- i )


\ Check collision between two circles : Vector2 center1, float radius1, Vector2 center2, float radius2
function: CheckCollisionCircles ( {%8} %f {%8} %f -- i )


\ Check collision between circle and rectangle : Vector2 center, float radius, Rectangle rec
function: CheckCollisionCircleRec ( {%8} %f {%16} -- i )


\ Check if circle collides with a line created betweeen two points [p1] and [p2] : Vector2 center, float radius, Vector2 p1, Vector2 p2
function: CheckCollisionCircleLine ( {%8} %f {%8} {%8} -- i )


\ Check if point is inside rectangle : Vector2 point, Rectangle rec
function: CheckCollisionPointRec ( {%8} {%16} -- i )


\ Check if point is inside circle : Vector2 point, Vector2 center, float radius
function: CheckCollisionPointCircle ( {%8} {%8} %f -- i )


\ Check if point is inside a triangle : Vector2 point, Vector2 p1, Vector2 p2, Vector2 p3
function: CheckCollisionPointTriangle ( {%8} {%8} {%8} {%8} -- i )


\ Check if point belongs to line created between two points [p1] and [p2] with defined margin in pixels [threshold] : Vector2 point, Vector2 p1, Vector2 p2, int threshold
function: CheckCollisionPointLine ( {%8} {%8} {%8} i -- i )


\ Check if point is within a polygon described by array of vertices : Vector2 point, const Vector2 *points, int pointCount
function: CheckCollisionPointPoly ( {%8} a i -- i )


\ Check the collision between two lines defined by two points each, returns collision point by reference : Vector2 startPos1, Vector2 endPos1, Vector2 startPos2, Vector2 endPos2, Vec
function: CheckCollisionLines ( {%8} {%8} {%8} {%8} a -- i )


\ Get collision rectangle for two rectangles collision : Rectangle rec1, Rectangle rec2
function: GetCollisionRec ( {%16} {%16} -- {%16} )

\ Image loading Module
\ NOTE: These Module do not require GPU access

\ Load image from file into CPU memory (RAM) : const char *fileName
function: LoadImage ( a -- {24} )


\ Load image from RAW file data : const char *fileName, int width, int height, int format, int headerSize
function: LoadImageRaw ( a i i i i -- {24} )


\ Load image sequence from file (frames appended to image.data) : const char *fileName, int *frames
function: LoadImageAnim ( a a -- {24} )


\ Load image sequence from memory buffer : const char *fileType, const unsigned char *fileData, int dataSize, int *frames
function: LoadImageAnimFromMemory ( a a i a -- {24} )


\ Load image from memory buffer, fileType refers to extension: i.e. '.png' : const char *fileType, const unsigned char *fileData, int dataSize
function: LoadImageFromMemory ( a a i -- {24} )


\ Load image from GPU texture data : Texture2D texture
function: LoadImageFromTexture ( {20} -- {24} )


\ Load image from screen buffer and (screenshot) : void
function: LoadImageFromScreen ( -- {24} )


\ Check if an image is valid (data and parameters) : Image image
function: IsImageValid ( {24} -- i )


\ Unload image from CPU memory (RAM) : Image image
function: UnloadImage ( {24} -- )


\ Export image data to file, returns true on success : Image image, const char *fileName
function: ExportImage ( {24} a -- i )


\ Export image to memory buffer : Image image, const char *fileType, int *fileSize
function: ExportImageToMemory ( {24} a a -- a )


\ Export image as code file defining an array of bytes, returns true on success : Image image, const char *fileName
function: ExportImageAsCode ( {24} a -- i )

\ Image generation Module

\ Generate image: plain color : int width, int height, Color color
function: GenImageColor ( i i u -- {24} )


\ Generate image: linear gradient, direction in degrees [0..360], 0=Vertical gradient : int width, int height, int direction, Color start, Color end
function: GenImageGradientLinear ( i i i u u -- {24} )


\ Generate image: radial gradient : int width, int height, float density, Color inner, Color outer
function: GenImageGradientRadial ( i i %f u u -- {24} )


\ Generate image: square gradient : int width, int height, float density, Color inner, Color outer
function: GenImageGradientSquare ( i i %f u u -- {24} )


\ Generate image: checked : int width, int height, int checksX, int checksY, Color col1, Color col2
function: GenImageChecked ( i i i i u u -- {24} )


\ Generate image: white noise : int width, int height, float factor
function: GenImageWhiteNoise ( i i %f -- {24} )


\ Generate image: perlin noise : int width, int height, int offsetX, int offsetY, float scale
function: GenImagePerlinNoise ( i i i i %f -- {24} )


\ Generate image: cellular algorithm, bigger tileSize means bigger cells : int width, int height, int tileSize
function: GenImageCellular ( i i i -- {24} )


\ Generate image: grayscale image from text data : int width, int height, const char *text
function: GenImageText ( i i a -- {24} )

\ Image manipulation Module

\ Create an image duplicate (useful for transformations) : Image image
function: ImageCopy ( {24} -- {24} )


\ Create an image from another image piece : Image image, Rectangle rec
function: ImageFromImage ( {24} {%16} -- {24} )


\ Create an image from a selected channel of another image (GRAYSCALE) : Image image, int selectedChannel
function: ImageFromChannel ( {24} i -- {24} )


\ Create an image from text (default font) : const char *text, int fontSize, Color color
function: ImageText ( a i u -- {24} )


\ Create an image from text (custom sprite font) : Font font, const char *text, float fontSize, float spacing, Color tint
function: ImageTextEx ( {48} a %f %f u -- {24} )


\ Convert image data to desired format : Image *image, int newFormat
function: ImageFormat ( a i -- )


\ Convert image to POT (power-of-two) : Image *image, Color fill
function: ImageToPOT ( a u -- )


\ Crop an image to a defined rectangle : Image *image, Rectangle crop
function: ImageCrop ( a {%16} -- )


\ Crop image depending on alpha value : Image *image, float threshold
function: ImageAlphaCrop ( a %f -- )


\ Clear alpha channel to desired color : Image *image, Color color, float threshold
function: ImageAlphaClear ( a u %f -- )


\ Apply alpha mask to image : Image *image, Image alphaMask
function: ImageAlphaMask ( a {24} -- )


\ Premultiply alpha channel : Image *image
function: ImageAlphaPremultiply ( a -- )


\ Apply Gaussian blur using a box blur approximation : Image *image, int blurSize
function: ImageBlurGaussian ( a i -- )


\ Apply custom square convolution kernel to image : Image *image, const float *kernel, int kernelSize
function: ImageKernelConvolution ( a a i -- )


\ Resize image (Bicubic scaling algorithm) : Image *image, int newWidth, int newHeight
function: ImageResize ( a i i -- )


\ Resize image (Nearest-Neighbor scaling algorithm) : Image *image, int newWidth,int newHeight
function: ImageResizeNN ( a i i -- )


\ Resize canvas and fill with color : Image *image, int newWidth, int newHeight, int offsetX, int offsetY, Color fill
function: ImageResizeCanvas ( a i i i i u -- )


\ Compute all mipmap levels for a provided image : Image *image
function: ImageMipmaps ( a -- )


\ Dither image data to 16bpp or lower (Floyd-Steinberg dithering) : Image *image, int rBpp, int gBpp, int bBpp, int aBpp
function: ImageDither ( a i i i i -- )


\ Flip image vertically : Image *image
function: ImageFlipVertical ( a -- )


\ Flip image horizontally : Image *image
function: ImageFlipHorizontal ( a -- )


\ Rotate image by input angle in degrees (-359 to 359) : Image *image, int degrees
function: ImageRotate ( a i -- )


\ Rotate image clockwise 90deg : Image *image
function: ImageRotateCW ( a -- )


\ Rotate image counter-clockwise 90deg : Image *image
function: ImageRotateCCW ( a -- )


\ Modify image color: tint : Image *image, Color color
function: ImageColorTint ( a u -- )


\ Modify image color: invert : Image *image
function: ImageColorInvert ( a -- )


\ Modify image color: grayscale : Image *image
function: ImageColorGrayscale ( a -- )


\ Modify image color: contrast (-100 to 100) : Image *image, float contrast
function: ImageColorContrast ( a %f -- )


\ Modify image color: brightness (-255 to 255) : Image *image, int brightness
function: ImageColorBrightness ( a i -- )


\ Modify image color: replace color : Image *image, Color color, Color replace
function: ImageColorReplace ( a u u -- )


\ Load color data from image as a Color array (RGBA - 32bit) : Image image
function: LoadImageColors ( {24} -- a )


\ Load colors palette from image as a Color array (RGBA - 32bit) : Image image, int maxPaletteSize, int *colorCount
function: LoadImagePalette ( {24} i a -- a )


\ Unload color data loaded with LoadImageColors() : Color *colors
function: UnloadImageColors ( a -- )


\ Unload colors palette loaded with LoadImagePalette() : Color *colors
function: UnloadImagePalette ( a -- )


\ Get image alpha border rectangle : Image image, float threshold
function: GetImageAlphaBorder ( {24} %f -- {%16} )


\ Get image pixel color at (x, y) position : Image image, int x, int y
function: GetImageColor ( {24} i i -- u )

\ Image drawing Module
\ NOTE: Image software-rendering Module (CPU)

\ Clear image background with given color : Image *dst, Color color
function: ImageClearBackground ( a u -- )


\ Draw pixel within an image : Image *dst, int posX, int posY, Color color
function: ImageDrawPixel ( a i i u -- )


\ Draw pixel within an image (Vector version) : Image *dst, Vector2 position, Color color
function: ImageDrawPixelV ( a {%8} u -- )


\ Draw line within an image : Image *dst, int startPosX, int startPosY, int endPosX, int endPosY, Color color
function: ImageDrawLine ( a i i i i u -- )


\ Draw line within an image (Vector version) : Image *dst, Vector2 start, Vector2 end, Color color
function: ImageDrawLineV ( a {%8} {%8} u -- )


\ Draw a line defining thickness within an image : Image *dst, Vector2 start, Vector2 end, int thick, Color color
function: ImageDrawLineEx ( a {%8} {%8} i u -- )


\ Draw a filled circle within an image : Image *dst, int centerX, int centerY, int radius, Color color
function: ImageDrawCircle ( a i i i u -- )


\ Draw a filled circle within an image (Vector version) : Image *dst, Vector2 center, int radius, Color color
function: ImageDrawCircleV ( a {%8} i u -- )


\ Draw circle outline within an image : Image *dst, int centerX, int centerY, int radius, Color color
function: ImageDrawCircleLines ( a i i i u -- )


\ Draw circle outline within an image (Vector version) : Image *dst, Vector2 center, int radius, Color color
function: ImageDrawCircleLinesV ( a {%8} i u -- )


\ Draw rectangle within an image : Image *dst, int posX, int posY, int width, int height, Color color
function: ImageDrawRectangle ( a i i i i u -- )


\ Draw rectangle within an image (Vector version) : Image *dst, Vector2 position, Vector2 size, Color color
function: ImageDrawRectangleV ( a {%8} {%8} u -- )


\ Draw rectangle within an image : Image *dst, Rectangle rec, Color color
function: ImageDrawRectangleRec ( a {%16} u -- )


\ Draw rectangle lines within an image : Image *dst, Rectangle rec, int thick, Color color
function: ImageDrawRectangleLines ( a {%16} i u -- )


\ Draw triangle within an image : Image *dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color
function: ImageDrawTriangle ( a {%8} {%8} {%8} u -- )


\ Draw triangle with interpolated colors within an image : Image *dst, Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3
function: ImageDrawTriangleEx ( a {%8} {%8} {%8} u u u -- )


\ Draw triangle outline within an image : Image *dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color
function: ImageDrawTriangleLines ( a {%8} {%8} {%8} u -- )


\ Draw a triangle fan defined by points within an image (first vertex is the center) : Image *dst, Vector2 *points, int pointCount, Color color
function: ImageDrawTriangleFan ( a a i u -- )


\ Draw a triangle strip defined by points within an image : Image *dst, Vector2 *points, int pointCount, Color color
function: ImageDrawTriangleStrip ( a a i u -- )


\ Draw a source image within a destination image (tint applied to source) : Image *dst, Image src, Rectangle srcRec, Rectangle dstRec, Color tint
function: ImageDraw ( a {24} {%16} {%16} u -- )


\ Draw text (using default font) within an image (destination) : Image *dst, const char *text, int posX, int posY, int fontSize, Color color
function: ImageDrawText ( a a i i i u -- )


\ Draw text (custom sprite font) within an image (destination) : Image *dst, Font font, const char *text, Vector2 position, float fontSize, float spacing, Color tint
function: ImageDrawTextEx ( a {48} a {%8} %f %f u -- )

\ Texture loading Module
\ NOTE: These Module require GPU access

\ Load texture from file into GPU memory (VRAM) : const char *fileName
function: LoadTexture ( a -- {20} )


\ Load texture from image data : Image image
function: LoadTextureFromImage ( {24} -- {20} )


\ Load cubemap from image, multiple image cubemap layouts supported : Image image, int layout
function: LoadTextureCubemap ( {24} i -- {20} )


\ Load texture for rendering (framebuffer) : int width, int height
function: LoadRenderTexture ( i i -- {44} )


\ Check if a texture is valid (loaded in GPU) : Texture2D texture
function: IsTextureValid ( {20} -- i )


\ Unload texture from GPU memory (VRAM) : Texture2D texture
function: UnloadTexture ( {20} -- )


\ Check if a render texture is valid (loaded in GPU) : RenderTexture2D target
function: IsRenderTextureValid ( {44} -- i )


\ Unload render texture from GPU memory (VRAM) : RenderTexture2D target
function: UnloadRenderTexture ( {44} -- )


\ Update GPU texture with new data : Texture2D texture, const void *pixels
function: UpdateTexture ( {20} a -- )


\ Update GPU texture rectangle with new data : Texture2D texture, Rectangle rec, const void *pixels
function: UpdateTextureRec ( {20} {%16} a -- )

\ Texture configuration Module

\ Generate GPU mipmaps for a texture : Texture2D *texture
function: GenTextureMipmaps ( a -- )


\ Set texture scaling filter mode : Texture2D texture, int filter
function: SetTextureFilter ( {20} i -- )


\ Set texture wrapping mode : Texture2D texture, int wrap
function: SetTextureWrap ( {20} i -- )

\ Texture drawing Module

\ Draw a Texture2D : Texture2D texture, int posX, int posY, Color tint
function: DrawTexture ( {20} i i u -- )


\ Draw a Texture2D with position defined as Vector2 : Texture2D texture, Vector2 position, Color tint
function: DrawTextureV ( {20} {%8} u -- )


\ Draw a Texture2D with extended parameters : Texture2D texture, Vector2 position, float rotation, float scale, Color tint
function: DrawTextureEx ( {20} {%8} %f %f u -- )


\ Draw a part of a texture defined by a rectangle : Texture2D texture, Rectangle source, Vector2 position, Color tint
function: DrawTextureRec ( {20} {%16} {%8} u -- )


\ Draw a part of a texture defined by a rectangle with 'pro' parameters : Texture2D texture, Rectangle source, Rectangle dest, Vector2 origin, float rotation, Color tint
function: DrawTexturePro ( {20} {%16} {%16} {%8} %f u -- )


\ Draws a texture (or part of it) that stretches or shrinks nicely : Texture2D texture, NPatchInfo nPatchInfo, Rectangle dest, Vector2 origin, float rotation, Color tint
function: DrawTextureNPatch ( {20} {36} {%16} {%8} %f u -- )

\ Color/pixel related Module

\ Check if two colors are equal : Color col1, Color col2
function: ColorIsEqual ( u u -- i )


\ Get color with alpha applied, alpha goes from 0.0f to 1.0f : Color color, float alpha
function: Fade ( u %f -- u )


\ Get hexadecimal value for a Color (0xRRGGBBAA) : Color color
function: ColorToInt ( u -- i )


\ Get Color normalized as float [0..1] : Color color
function: ColorNormalize ( u -- {%16} )


\ Get Color from normalized values [0..1] : Vector4 normalized
function: ColorFromNormalized ( {%16} -- u )


\ Get HSV values for a Color, hue [0..360], saturation/value [0..1] : Color color
function: ColorToHSV ( u -- {%12} )


\ Get a Color from HSV values, hue [0..360], saturation/value [0..1] : float hue, float saturation, float value
function: ColorFromHSV ( %f %f %f -- u )


\ Get color multiplied with another color : Color color, Color tint
function: ColorTint ( u u -- u )


\ Get color with brightness correction, brightness factor goes from -1.0f to 1.0f : Color color, float factor
function: ColorBrightness ( u %f -- u )


\ Get color with contrast correction, contrast values between -1.0f and 1.0f : Color color, float contrast
function: ColorContrast ( u %f -- u )


\ Get color with alpha applied, alpha goes from 0.0f to 1.0f : Color color, float alpha
function: ColorAlpha ( u %f -- u )


\ Get src alpha-blended into dst color with tint : Color dst, Color src, Color tint
function: ColorAlphaBlend ( u u u -- u )


\ Get color lerp interpolation between two colors, factor [0.0f..1.0f] : Color color1, Color color2, float factor
function: ColorLerp ( u u %f -- u )


\ Get Color structure from hexadecimal value : unsigned int hexValue
function: GetColor ( u -- u )


\ Get Color from a source pixel pointer of certain format : void *srcPtr, int format
function: GetPixelColor ( a i -- u )


\ Set color formatted into destination pixel pointer : void *dstPtr, Color color, int format
function: SetPixelColor ( a u i -- )


\ Get pixel data size in bytes for certain format : int width, int height, int format
function: GetPixelDataSize ( i i i -- i )

\ Font loading/unloading Module

\ Get the default Font : void
function: GetFontDefault ( -- {48} )


\ Load font from file into GPU memory (VRAM) : const char *fileName
function: LoadFont ( a -- {48} )


\ Load font from file with extended parameters, use NULL for codepoints and 0 for codepointCount to load the default character set, font size is provided in pixels height : const cha
function: LoadFontEx ( a i a i -- {48} )


\ Load font from Image (XNA style) : Image image, Color key, int firstChar
function: LoadFontFromImage ( {24} u i -- {48} )


\ Load font from memory buffer, fileType refers to extension: i.e. '.ttf' : const char *fileType, const unsigned char *fileData, int dataSize, int fontSize, int *codepoints, int code
function: LoadFontFromMemory ( a a i i a i -- {48} )


\ Check if a font is valid (font data loaded, WARNING: GPU texture not checked) : Font font
function: IsFontValid ( {48} -- i )


\ Load font data for further use : const unsigned char *fileData, int dataSize, int fontSize, int *codepoints, int codepointCount, int type
function: LoadFontData ( a i i a i i -- a )


\ Generate image font atlas using chars info : const GlyphInfo *glyphs, Rectangle **glyphRecs, int glyphCount, int fontSize, int padding, int packMethod
function: GenImageFontAtlas ( a a i i i i -- {24} )


\ Unload font chars info data (RAM) : GlyphInfo *glyphs, int glyphCount
function: UnloadFontData ( a i -- )


\ Unload font from GPU memory (VRAM) : Font font
function: UnloadFont ( {48} -- )


\ Export font as code file, returns true on success : Font font, const char *fileName
function: ExportFontAsCode ( {48} a -- i )

\ Text drawing Module

\ Draw current FPS : int posX, int posY
function: DrawFPS ( i i -- )


\ Draw text (using default font) : const char *text, int posX, int posY, int fontSize, Color color
function: DrawText ( a i i i u -- )


\ Draw text using font and additional parameters : Font font, const char *text, Vector2 position, float fontSize, float spacing, Color tint
function: DrawTextEx ( {48} a {%8} %f %f u -- )


\ Draw text using Font and pro parameters (rotation) : Font font, const char *text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint
function: DrawTextPro ( {48} a {%8} {%8} %f %f %f u -- )


\ Draw one character (codepoint) : Font font, int codepoint, Vector2 position, float fontSize, Color tint
function: DrawTextCodepoint ( {48} i {%8} %f u -- )


\ Draw multiple character (codepoint) : Font font, const int *codepoints, int codepointCount, Vector2 position, float fontSize, float spacing, Color tint
function: DrawTextCodepoints ( {48} a i {%8} %f %f u -- )

\ Text font info Module

\ Set vertical line spacing when drawing with line-breaks : int spacing
function: SetTextLineSpacing ( i -- )


\ Measure string width for default font : const char *text, int fontSize
function: MeasureText ( a i -- i )


\ Measure string size for Font : Font font, const char *text, float fontSize, float spacing
function: MeasureTextEx ( {48} a %f %f -- {%8} )


\ Get glyph index position in font for a codepoint (unicode character), fallback to '?' if not found : Font font, int codepoint
function: GetGlyphIndex ( {48} i -- i )


\ Get glyph font info data for a codepoint (unicode character), fallback to '?' if not found : Font font, int codepoint
function: GetGlyphInfo ( {48} i -- {40} )


\ Get glyph rectangle in font atlas for a codepoint (unicode character), fallback to '?' if not found : Font font, int codepoint
function: GetGlyphAtlasRec ( {48} i -- {%16} )

\ Text codepoints management Module (unicode characters)

\ Load UTF-8 text encoded from codepoints array : const int *codepoints, int length
function: LoadUTF8 ( a i -- a )


\ Unload UTF-8 text encoded from codepoints array : char *text
function: UnloadUTF8 ( a -- )


\ Load all codepoints from a UTF-8 text string, codepoints count returned by parameter : const char *text, int *count
function: LoadCodepoints ( a a -- a )


\ Unload codepoints data from memory : int *codepoints
function: UnloadCodepoints ( a -- )


\ Get total number of codepoints in a UTF-8 encoded string : const char *text
function: GetCodepointCount ( a -- i )


\ Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure : const char *text, int *codepointSize
function: GetCodepoint ( a a -- i )


\ Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure : const char *text, int *codepointSize
function: GetCodepointNext ( a a -- i )


\ Get previous codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure : const char *text, int *codepointSize
function: GetCodepointPrevious ( a a -- i )


\ Encode one codepoint into UTF-8 byte array (array length returned as parameter) : int codepoint, int *utf8Size
function: CodepointToUTF8 ( i a -- a )

\ Text strings management Module (no UTF-8 strings, only byte chars)

\ Copy one string to another, returns bytes copied : char *dst, const char *src
function: TextCopy ( a a -- i )


\ Check if two text string are equal : const char *text1, const char *text2
function: TextIsEqual ( a a -- i )


\ Get text length, checks for '\0' ending : const char *text
function: TextLength ( a -- u )


\ Text formatting with variables (sprintf() style) : const char *text, ...
function: TextFormat ( a -- a )


\ Get a piece of a text string : const char *text, int position, int length
function: TextSubtext ( a i i -- a )


\ Replace text string (WARNING: memory must be freed!) : const char *text, const char *replace, const char *by
function: TextReplace ( a a a -- a )


\ Insert text in a position (WARNING: memory must be freed!) : const char *text, const char *insert, int position
function: TextInsert ( a a i -- a )


\ Join text strings with delimiter : const char **textList, int count, const char *delimiter
function: TextJoin ( a i a -- a )


\ Split text into multiple strings : const char *text, char delimiter, int *count
function: TextSplit ( a a a -- *a )


\ Append text at specific position and move cursor! : char *text, const char *append, int *position
function: TextAppend ( a a a -- )


\ Find first text occurrence within a string : const char *text, const char *find
function: TextFindIndex ( a a -- i )


\ Get upper case version of provided string : const char *text
function: TextToUpper ( a -- a )


\ Get lower case version of provided string : const char *text
function: TextToLower ( a -- a )


\ Get Pascal case notation version of provided string : const char *text
function: TextToPascal ( a -- a )


\ Get Snake case notation version of provided string : const char *text
function: TextToSnake ( a -- a )


\ Get Camel case notation version of provided string : const char *text
function: TextToCamel ( a -- a )


\ Get integer value from text (negative values not supported) : const char *text
function: TextToInteger ( a -- i )


\ Get float value from text (negative values not supported) : const char *text
function: TextToFloat ( a -- %f )

\ Basic geometric 3D shapes drawing Module

\ Draw a line in 3D world space : Vector3 startPos, Vector3 endPos, Color color
function: DrawLine3D ( {%12} {%12} u -- )


\ Draw a point in 3D space, actually a small line : Vector3 position, Color color
function: DrawPoint3D ( {%12} u -- )


\ Draw a circle in 3D world space : Vector3 center, float radius, Vector3 rotationAxis, float rotationAngle, Color color
function: DrawCircle3D ( {%12} %f {%12} %f u -- )


\ Draw a color-filled triangle (vertex in counter-clockwise order!) : Vector3 v1, Vector3 v2, Vector3 v3, Color color
function: DrawTriangle3D ( {%12} {%12} {%12} u -- )


\ Draw a triangle strip defined by points : const Vector3 *points, int pointCount, Color color
function: DrawTriangleStrip3D ( a i u -- )


\ Draw cube : Vector3 position, float width, float height, float length, Color color
function: DrawCube ( {%12} %f %f %f u -- )


\ Draw cube (Vector version) : Vector3 position, Vector3 size, Color color
function: DrawCubeV ( {%12} {%12} u -- )


\ Draw cube wires : Vector3 position, float width, float height, float length, Color color
function: DrawCubeWires ( {%12} %f %f %f u -- )


\ Draw cube wires (Vector version) : Vector3 position, Vector3 size, Color color
function: DrawCubeWiresV ( {%12} {%12} u -- )


\ Draw sphere : Vector3 centerPos, float radius, Color color
function: DrawSphere ( {%12} %f u -- )


\ Draw sphere with extended parameters : Vector3 centerPos, float radius, int rings, int slices, Color color
function: DrawSphereEx ( {%12} %f i i u -- )


\ Draw sphere wires : Vector3 centerPos, float radius, int rings, int slices, Color color
function: DrawSphereWires ( {%12} %f i i u -- )


\ Draw a cylinder/cone : Vector3 position, float radiusTop, float radiusBottom, float height, int slices, Color color
function: DrawCylinder ( {%12} %f %f %f i u -- )


\ Draw a cylinder with base at startPos and top at endPos : Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color
function: DrawCylinderEx ( {%12} {%12} %f %f i u -- )


\ Draw a cylinder/cone wires : Vector3 position, float radiusTop, float radiusBottom, float height, int slices, Color color
function: DrawCylinderWires ( {%12} %f %f %f i u -- )


\ Draw a cylinder wires with base at startPos and top at endPos : Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color
function: DrawCylinderWiresEx ( {%12} {%12} %f %f i u -- )


\ Draw a capsule with the center of its sphere caps at startPos and endPos : Vector3 startPos, Vector3 endPos, float radius, int slices, int rings, Color color
function: DrawCapsule ( {%12} {%12} %f i i u -- )


\ Draw capsule wireframe with the center of its sphere caps at startPos and endPos : Vector3 startPos, Vector3 endPos, float radius, int slices, int rings, Color color
function: DrawCapsuleWires ( {%12} {%12} %f i i u -- )


\ Draw a plane XZ : Vector3 centerPos, Vector2 size, Color color
function: DrawPlane ( {%12} {%8} u -- )


\ Draw a ray line : Ray ray, Color color
function: DrawRay ( {24} u -- )


\ Draw a grid (centered at (0, 0, 0)) : int slices, float spacing
function: DrawGrid ( i %f -- )

\ Model management Module

\ Load model from files (meshes and materials) : const char *fileName
function: LoadModel ( a -- {120} )


\ Load model from generated mesh (default material) : Mesh mesh
function: LoadModelFromMesh ( {120} -- {120} )


\ Check if a model is valid (loaded in GPU, VAO/VBOs) : Model model
function: IsModelValid ( {120} -- i )


\ Unload model (including meshes) from memory (RAM and/or VRAM) : Model model
function: UnloadModel ( {120} -- )


\ Compute model bounding box limits (considers all meshes) : Model model
function: GetModelBoundingBox ( {120} -- {24} )

\ Model drawing Module

\ Draw a model (with texture if set) : Model model, Vector3 position, float scale, Color tint
function: DrawModel ( {120} {%12} %f u -- )


\ Draw a model with extended parameters : Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint
function: DrawModelEx ( {120} {%12} {%12} %f {%12} u -- )


\ Draw a model wires (with texture if set) : Model model, Vector3 position, float scale, Color tint
function: DrawModelWires ( {120} {%12} %f u -- )


\ Draw a model wires (with texture if set) with extended parameters : Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint
function: DrawModelWiresEx ( {120} {%12} {%12} %f {%12} u -- )


\ Draw a model as points : Model model, Vector3 position, float scale, Color tint
function: DrawModelPoints ( {120} {%12} %f u -- )


\ Draw a model as points with extended parameters : Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint
function: DrawModelPointsEx ( {120} {%12} {%12} %f {%12} u -- )


\ Draw bounding box (wires) : BoundingBox box, Color color
function: DrawBoundingBox ( {24} u -- )


\ Draw a billboard texture : Camera camera, Texture2D texture, Vector3 position, float scale, Color tint
function: DrawBillboard ( {44} {20} {%12} %f u -- )


\ Draw a billboard texture defined by source : Camera camera, Texture2D texture, Rectangle source, Vector3 position, Vector2 size, Color tint
function: DrawBillboardRec ( {44} {20} {%16} {%12} {%8} u -- )


\ Draw a billboard texture defined by source and rotation : Camera camera, Texture2D texture, Rectangle source, Vector3 position, Vector3 up, Vector2 size, Vector2 origin, float rota
function: DrawBillboardPro ( {44} {20} {%16} {%12} {%12} {%8} {%8} %f u -- )

\ Mesh management Module

\ Upload mesh vertex data in GPU and provide VAO/VBO ids : Mesh *mesh, bool dynamic
function: UploadMesh ( a i -- )


\ Update mesh vertex data in GPU for a specific buffer index : Mesh mesh, int index, const void *data, int dataSize, int offset
function: UpdateMeshBuffer ( {120} i a i i -- )


\ Unload mesh data from CPU and GPU : Mesh mesh
function: UnloadMesh ( {120} -- )


\ Draw a 3d mesh with material and transform : Mesh mesh, Material material, Matrix transform
function: DrawMesh ( {120} {40} {64} -- )


\ Draw multiple mesh instances with material and different transforms : Mesh mesh, Material material, const Matrix *transforms, int instances
function: DrawMeshInstanced ( {120} {40} a i -- )


\ Compute mesh bounding box limits : Mesh mesh
function: GetMeshBoundingBox ( {120} -- {24} )


\ Compute mesh tangents : Mesh *mesh
function: GenMeshTangents ( a -- )


\ Export mesh data to file, returns true on success : Mesh mesh, const char *fileName
function: ExportMesh ( {120} a -- i )


\ Export mesh as code file (.h) defining multiple arrays of vertex attributes : Mesh mesh, const char *fileName
function: ExportMeshAsCode ( {120} a -- i )

\ Mesh generation Module

\ Generate polygonal mesh : int sides, float radius
function: GenMeshPoly ( i %f -- {120} )


\ Generate plane mesh (with subdivisions) : float width, float length, int resX, int resZ
function: GenMeshPlane ( %f %f i i -- {120} )


\ Generate cuboid mesh : float width, float height, float length
function: GenMeshCube ( %f %f %f -- {120} )


\ Generate sphere mesh (standard sphere) : float radius, int rings, int slices
function: GenMeshSphere ( %f i i -- {120} )


\ Generate half-sphere mesh (no bottom cap) : float radius, int rings, int slices
function: GenMeshHemiSphere ( %f i i -- {120} )


\ Generate cylinder mesh : float radius, float height, int slices
function: GenMeshCylinder ( %f %f i -- {120} )


\ Generate cone/pyramid mesh : float radius, float height, int slices
function: GenMeshCone ( %f %f i -- {120} )


\ Generate torus mesh : float radius, float size, int radSeg, int sides
function: GenMeshTorus ( %f %f i i -- {120} )


\ Generate trefoil knot mesh : float radius, float size, int radSeg, int sides
function: GenMeshKnot ( %f %f i i -- {120} )


\ Generate heightmap mesh from image data : Image heightmap, Vector3 size
function: GenMeshHeightmap ( {24} {%12} -- {120} )


\ Generate cubes-based map mesh from image data : Image cubicmap, Vector3 cubeSize
function: GenMeshCubicmap ( {24} {%12} -- {120} )

\ Material loading/unloading Module

\ Load materials from model file : const char *fileName, int *materialCount
function: LoadMaterials ( a a -- a )


\ Load default material (Supports: DIFFUSE, SPECULAR, NORMAL maps) : void
function: LoadMaterialDefault ( -- {40} )


\ Check if a material is valid (shader assigned, map textures loaded in GPU) : Material material
function: IsMaterialValid ( {40} -- i )


\ Unload material from GPU memory (VRAM) : Material material
function: UnloadMaterial ( {40} -- )


\ Set texture for a material map type (MATERIAL_MAP_DIFFUSE, MATERIAL_MAP_SPECULAR...) : Material *material, int mapType, Texture2D texture
function: SetMaterialTexture ( a i {20} -- )


\ Set material for a mesh : Model *model, int meshId, int materialId
function: SetModelMeshMaterial ( a i i -- )

\ Model animations loading/unloading Module

\ Load model animations from file : const char *fileName, int *animCount
function: LoadModelAnimations ( a a -- a )


\ Update model animation pose (CPU) : Model model, ModelAnimation anim, int frame
function: UpdateModelAnimation ( {120} {56} i -- )


\ Update model animation mesh bone matrices (GPU skinning) : Model model, ModelAnimation anim, int frame
function: UpdateModelAnimationBones ( {120} {56} i -- )


\ Unload animation data : ModelAnimation anim
function: UnloadModelAnimation ( {56} -- )


\ Unload animation array data : ModelAnimation *animations, int animCount
function: UnloadModelAnimations ( a i -- )


\ Check model animation skeleton match : Model model, ModelAnimation anim
function: IsModelAnimationValid ( {120} {56} -- i )

\ Collision detection Module

\ Check collision between two spheres : Vector3 center1, float radius1, Vector3 center2, float radius2
function: CheckCollisionSpheres ( {%12} %f {%12} %f -- i )


\ Check collision between two bounding boxes : BoundingBox box1, BoundingBox box2
function: CheckCollisionBoxes ( {24} {24} -- i )


\ Check collision between box and sphere : BoundingBox box, Vector3 center, float radius
function: CheckCollisionBoxSphere ( {24} {%12} %f -- i )


\ Get collision info between ray and sphere : Ray ray, Vector3 center, float radius
function: GetRayCollisionSphere ( {24} {%12} %f -- {32} )


\ Get collision info between ray and box : Ray ray, BoundingBox box
function: GetRayCollisionBox ( {24} {24} -- {32} )


\ Get collision info between ray and mesh : Ray ray, Mesh mesh, Matrix transform
function: GetRayCollisionMesh ( {24} {120} {64} -- {32} )


\ Get collision info between ray and triangle : Ray ray, Vector3 p1, Vector3 p2, Vector3 p3
function: GetRayCollisionTriangle ( {24} {%12} {%12} {%12} -- {32} )


\ Get collision info between ray and quad : Ray ray, Vector3 p1, Vector3 p2, Vector3 p3, Vector3 p4
function: GetRayCollisionQuad ( {24} {%12} {%12} {%12} {%12} -- {32} )

\ Audio device management Module

\ Initialize audio device and context : void
function: InitAudioDevice ( -- )


\ Close the audio device and context : void
function: CloseAudioDevice ( -- )


\ Check if audio device has been initialized successfully : void
function: IsAudioDeviceReady ( -- i )


\ Set master volume (listener) : float volume
function: SetMasterVolume ( %f -- )


\ Get master volume (listener) : void
function: GetMasterVolume ( -- %f )

\ Wave/Sound loading/unloading Module

\ Load wave data from file : const char *fileName
function: LoadWave ( a -- {24} )


\ Load wave from memory buffer, fileType refers to extension: i.e. '.wav' : const char *fileType, const unsigned char *fileData, int dataSize
function: LoadWaveFromMemory ( a a i -- {24} )


\ Checks if wave data is valid (data loaded and parameters) : Wave wave
function: IsWaveValid ( {24} -- i )


\ Load sound from file : const char *fileName
function: LoadSound ( a -- {40} )


\ Load sound from wave data : Wave wave
function: LoadSoundFromWave ( {24} -- {40} )


\ Create a new sound that shares the same sample data as the source sound, does not own the sound data : Sound source
function: LoadSoundAlias ( {40} -- {40} )


\ Checks if a sound is valid (data loaded and buffers initialized) : Sound sound
function: IsSoundValid ( {40} -- i )


\ Update sound buffer with new data : Sound sound, const void *data, int sampleCount
function: UpdateSound ( {40} a i -- )


\ Unload wave data : Wave wave
function: UnloadWave ( {24} -- )


\ Unload sound : Sound sound
function: UnloadSound ( {40} -- )


\ Unload a sound alias (does not deallocate sample data) : Sound alias
function: UnloadSoundAlias ( {40} -- )


\ Export wave data to file, returns true on success : Wave wave, const char *fileName
function: ExportWave ( {24} a -- i )


\ Export wave sample data to code (.h), returns true on success : Wave wave, const char *fileName
function: ExportWaveAsCode ( {24} a -- i )

\ Wave/Sound management Module

\ Play a sound : Sound sound
function: PlaySound ( {40} -- )


\ Stop playing a sound : Sound sound
function: StopSound ( {40} -- )


\ Pause a sound : Sound sound
function: PauseSound ( {40} -- )


\ Resume a paused sound : Sound sound
function: ResumeSound ( {40} -- )


\ Check if a sound is currently playing : Sound sound
function: IsSoundPlaying ( {40} -- i )


\ Set volume for a sound (1.0 is max level) : Sound sound, float volume
function: SetSoundVolume ( {40} %f -- )


\ Set pitch for a sound (1.0 is base level) : Sound sound, float pitch
function: SetSoundPitch ( {40} %f -- )


\ Set pan for a sound (0.5 is center) : Sound sound, float pan
function: SetSoundPan ( {40} %f -- )


\ Copy a wave to a new wave : Wave wave
function: WaveCopy ( {24} -- {24} )


\ Crop a wave to defined frames range : Wave *wave, int initFrame, int finalFrame
function: WaveCrop ( a i i -- )


\ Convert wave data to desired format : Wave *wave, int sampleRate, int sampleSize, int channels
function: WaveFormat ( a i i i -- )


\ Load samples data from wave as a 32bit float data array : Wave wave
function: LoadWaveSamples ( {24} -- a )


\ Unload samples data loaded with LoadWaveSamples() : float *samples
function: UnloadWaveSamples ( a -- )

\ Music management Module

\ Load music stream from file : const char *fileName
function: LoadMusicStream ( a -- {56} )


\ Load music stream from data : const char *fileType, const unsigned char *data, int dataSize
function: LoadMusicStreamFromMemory ( a a i -- {56} )


\ Checks if a music stream is valid (context and buffers initialized) : Music music
function: IsMusicValid ( {56} -- i )


\ Unload music stream : Music music
function: UnloadMusicStream ( {56} -- )


\ Start music playing : Music music
function: PlayMusicStream ( {56} -- )


\ Check if music is playing : Music music
function: IsMusicStreamPlaying ( {56} -- i )


\ Updates buffers for music streaming : Music music
function: UpdateMusicStream ( {56} -- )


\ Stop music playing : Music music
function: StopMusicStream ( {56} -- )


\ Pause music playing : Music music
function: PauseMusicStream ( {56} -- )


\ Resume playing paused music : Music music
function: ResumeMusicStream ( {56} -- )


\ Seek music to a position (in seconds) : Music music, float position
function: SeekMusicStream ( {56} %f -- )


\ Set volume for music (1.0 is max level) : Music music, float volume
function: SetMusicVolume ( {56} %f -- )


\ Set pitch for a music (1.0 is base level) : Music music, float pitch
function: SetMusicPitch ( {56} %f -- )


\ Set pan for a music (0.5 is center) : Music music, float pan
function: SetMusicPan ( {56} %f -- )


\ Get music time length (in seconds) : Music music
function: GetMusicTimeLength ( {56} -- %f )


\ Get current music time played (in seconds) : Music music
function: GetMusicTimePlayed ( {56} -- %f )

\ AudioStream management Module

\ Load audio stream (to stream raw audio pcm data) : unsigned int sampleRate, unsigned int sampleSize, unsigned int channels
function: LoadAudioStream ( u u u -- {32} )


\ Checks if an audio stream is valid (buffers initialized) : AudioStream stream
function: IsAudioStreamValid ( {32} -- i )


\ Unload audio stream and free memory : AudioStream stream
function: UnloadAudioStream ( {32} -- )


\ Update audio stream buffers with data : AudioStream stream, const void *data, int frameCount
function: UpdateAudioStream ( {32} a i -- )


\ Check if any audio stream buffers requires refill : AudioStream stream
function: IsAudioStreamProcessed ( {32} -- i )


\ Play audio stream : AudioStream stream
function: PlayAudioStream ( {32} -- )


\ Pause audio stream : AudioStream stream
function: PauseAudioStream ( {32} -- )


\ Resume audio stream : AudioStream stream
function: ResumeAudioStream ( {32} -- )


\ Check if audio stream is playing : AudioStream stream
function: IsAudioStreamPlaying ( {32} -- i )


\ Stop audio stream : AudioStream stream
function: StopAudioStream ( {32} -- )


\ Set volume for audio stream (1.0 is max level) : AudioStream stream, float volume
function: SetAudioStreamVolume ( {32} %f -- )


\ Set pitch for audio stream (1.0 is base level) : AudioStream stream, float pitch
function: SetAudioStreamPitch ( {32} %f -- )


\ Set pan for audio stream (0.5 is centered) : AudioStream stream, float pan
function: SetAudioStreamPan ( {32} %f -- )


\ Default size for new audio streams : int size
function: SetAudioStreamBufferSizeDefault ( i -- )


\ Audio thread callback to request new data : AudioStream stream, AudioCallback callback
function: SetAudioStreamCallback ( {32} a -- )


\ Attach audio stream processor to stream, receives the samples as 'float' : AudioStream stream, AudioCallback processor
function: AttachAudioStreamProcessor ( {32} a -- )


\ Detach audio stream processor from stream : AudioStream stream, AudioCallback processor
function: DetachAudioStreamProcessor ( {32} a -- )


\ Attach audio stream processor to the entire audio pipeline, receives the samples as 'float' : AudioCallback processor
function: AttachAudioMixedProcessor ( a -- )


\ Detach audio stream processor from the entire audio pipeline : AudioCallback processor
function: DetachAudioMixedProcessor ( a -- )

\ rlgl -- same shared library as raylib
\ Immediate mode

\ Initialize drawing mode (how to organize vertex)
function: rlBegin ( i -- )


\ Finish vertex providing
function: rlEnd ( -- )


\ Define one vertex (position) - 2 float
function: rlVertex2f ( %f %f -- )


\ Define one vertex (position) - 3 float
function: rlVertex3f ( %f %f %f -- )


\ Define one vertex (texture coord) - 2 float
function: rlTexCoord2f ( %f %f -- )


\ Define one vertex (normal) - 3 float
function: rlNormal3f ( %f %f %f -- )


\ Define one vertex (color) - 4 byte
function: rlColor4ub ( i i i i -- )


\ Define one vertex (color) - 3 float
function: rlColor3f ( %f %f %f -- )


\ Define one vertex (color) - 4 float
function: rlColor4f ( %f %f %f %f -- )


\ Set texture for next batch rendering
function: rlSetTexture ( u -- )


\ Check buffer overflow for vertex count
function: rlCheckRenderBatchLimit ( i -- i )


\ Update and draw default internal render batch
function: rlDrawRenderBatchActive ( -- )

\ rlgl matrix stack

\ Choose the current matrix to be transformed
function: rlMatrixMode ( i -- )


\ Push the current matrix to stack
function: rlPushMatrix ( -- )


\ Pop latest inserted matrix from stack
function: rlPopMatrix ( -- )


\ Reset current matrix to identity matrix
function: rlLoadIdentity ( -- )


\ Multiply current matrix by a translation matrix
function: rlTranslatef ( %f %f %f -- )


\ Multiply current matrix by a rotation matrix (angle, x, y, z)
function: rlRotatef ( %f %f %f %f -- )


\ Multiply current matrix by a scaling matrix
function: rlScalef ( %f %f %f -- )

\ rlgl blend mode

\ Set blending mode
function: rlSetBlendMode ( i -- )


\ Set blending mode factor and equation
function: rlSetBlendFactors ( i i i -- )

\ rlgl shader/texture state

\ Get default shader id
function: rlGetShaderIdDefault ( -- u )


\ Enable shader program
function: rlEnableShader ( u -- )


\ Disable shader program
function: rlDisableShader ( -- )


\ Enable texture
function: rlEnableTexture ( u -- )


\ Disable texture
function: rlDisableTexture ( -- )


\ Enable texture cubemap
function: rlEnableTextureCubemap ( u -- )


\ Disable texture cubemap
function: rlDisableTextureCubemap ( -- )


\ Select and activate a texture slot
function: rlActiveTextureSlot ( i -- )


\ Set shader value sampler
function: rlSetUniformSampler ( i u -- )

\ rlgl depth/color/culling state

\ Disable backface culling
function: rlDisableBackfaceCulling ( -- )


\ Enable backface culling
function: rlEnableBackfaceCulling ( -- )


\ Disable depth write (depth mask)
function: rlDisableDepthMask ( -- )


\ Enable depth write (depth mask)
function: rlEnableDepthMask ( -- )


\ Enable depth test
function: rlEnableDepthTest ( -- )


\ Disable depth test
function: rlDisableDepthTest ( -- )


\ Enable color blending
function: rlEnableColorBlend ( -- )


\ Disable color blending
function: rlDisableColorBlend ( -- )


\ Enable scissor test
function: rlEnableScissorTest ( -- )


\ Disable scissor test
function: rlDisableScissorTest ( -- )


\ Scissor test
function: rlScissor ( i i i i -- )

\ rlgl framebuffer

\ Load an empty framebuffer
function: rlLoadFramebuffer ( -- u )


\ Delete framebuffer from GPU
function: rlUnloadFramebuffer ( u -- )


\ Activate framebuffer (fbo id)
function: rlEnableFramebuffer ( u -- )


\ Activate default framebuffer
function: rlDisableFramebuffer ( -- )


\ Attach texture/renderbuffer to a framebuffer
function: rlFramebufferAttach ( u u i i i -- )


\ Verify framebuffer is complete
function: rlFramebufferComplete ( u -- i )


\ Bind framebuffer
function: rlBindFramebuffer ( i u -- )


\ Activate multiple draw color buffers
function: rlActiveDrawBuffers ( i -- )


\ Blit active framebuffer to destination: srcX srcY srcW srcH dstX dstY dstW dstH mask
function: rlBlitFramebuffer ( i i i i i i i i i -- )

\ rlgl texture management

\ Load texture data into GPU
function: rlLoadTexture ( a i i i i -- u )


\ Load depth texture/renderbuffer
function: rlLoadTextureDepth ( i i i -- u )


\ Unload texture from GPU memory
function: rlUnloadTexture ( u -- )

\ rlgl draw commands

\ Load and draw a quad
function: rlLoadDrawQuad ( -- )


\ Clear color and depth buffers
function: rlClearScreenBuffers ( -- )


\ Clear color buffer with color (r g b a bytes)
function: rlClearColor ( i i i i -- )


\ Set the viewport area
function: rlViewport ( i i i i -- )

\ rlgl matrix retrieval/set

\ Get internal modelview matrix
function: rlGetMatrixModelview ( -- {64} )


\ Get internal projection matrix
function: rlGetMatrixProjection ( -- {64} )


\ Set a custom modelview matrix
function: rlSetMatrixModelview ( {64} -- )


\ Set a custom projection matrix
function: rlSetMatrixProjection ( {64} -- )

\ rlgl shader uniforms

\ Get shader location uniform
function: rlGetLocationUniform ( u a -- i )


\ Set shader value uniform
function: rlSetUniform ( i a i i -- )

\ rlgl vertex buffers

\ Load a vertex buffer (data, size, dynamic)
function: rlLoadVertexBuffer ( a i i -- u )


\ Enable vertex array (VAO)
function: rlEnableVertexArray ( u -- i )


\ Disable vertex array (VAO)
function: rlDisableVertexArray ( -- )


\ Enable vertex attribute index
function: rlEnableVertexAttribute ( u -- )


\ Disable vertex attribute index
function: rlDisableVertexAttribute ( u -- )


\ Set vertex attribute (index, compSize, type, normalized, stride, ptr)
function: rlSetVertexAttribute ( u i i i i a -- )


\ Unload vertex buffer from GPU
function: rlUnloadVertexBuffer ( u -- )


