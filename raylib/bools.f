\ Mask C bool results to the low byte.
\ The System V ABI leaves every bit above that byte undefined.

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ChangeDirectory" image-xt constant rl-ChangeDirectory

\ ChangeDirectory with the bool limited to its low byte.

: ChangeDirectory ( a -- i )
    rl-ChangeDirectory call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionBoxSphere" image-xt constant rl-CheckCollisionBoxSphere

\ CheckCollisionBoxSphere with the bool limited to its low byte.

: CheckCollisionBoxSphere ( {24} {%12} %f -- i )
    rl-CheckCollisionBoxSphere call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionBoxes" image-xt constant rl-CheckCollisionBoxes

\ CheckCollisionBoxes with the bool limited to its low byte.

: CheckCollisionBoxes ( {24} {24} -- i )
    rl-CheckCollisionBoxes call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionCircleLine" image-xt constant rl-CheckCollisionCircleLine

\ CheckCollisionCircleLine with the bool limited to its low byte.

: CheckCollisionCircleLine ( {%8} %f {%8} {%8} -- i )
    rl-CheckCollisionCircleLine call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionCircleRec" image-xt constant rl-CheckCollisionCircleRec

\ CheckCollisionCircleRec with the bool limited to its low byte.

: CheckCollisionCircleRec ( {%8} %f {%16} -- i )
    rl-CheckCollisionCircleRec call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionCircles" image-xt constant rl-CheckCollisionCircles

\ CheckCollisionCircles with the bool limited to its low byte.

: CheckCollisionCircles ( {%8} %f {%8} %f -- i )
    rl-CheckCollisionCircles call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionLines" image-xt constant rl-CheckCollisionLines

\ CheckCollisionLines with the bool limited to its low byte.

: CheckCollisionLines ( {%8} {%8} {%8} {%8} a -- i )
    rl-CheckCollisionLines call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionPointCircle" image-xt constant rl-CheckCollisionPointCircle

\ CheckCollisionPointCircle with the bool limited to its low byte.

: CheckCollisionPointCircle ( {%8} {%8} %f -- i )
    rl-CheckCollisionPointCircle call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionPointLine" image-xt constant rl-CheckCollisionPointLine

\ CheckCollisionPointLine with the bool limited to its low byte.

: CheckCollisionPointLine ( {%8} {%8} {%8} i -- i )
    rl-CheckCollisionPointLine call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionPointPoly" image-xt constant rl-CheckCollisionPointPoly

\ CheckCollisionPointPoly with the bool limited to its low byte.

: CheckCollisionPointPoly ( {%8} a i -- i )
    rl-CheckCollisionPointPoly call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionPointRec" image-xt constant rl-CheckCollisionPointRec

\ CheckCollisionPointRec with the bool limited to its low byte.

: CheckCollisionPointRec ( {%8} {%16} -- i )
    rl-CheckCollisionPointRec call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionPointTriangle" image-xt constant rl-CheckCollisionPointTriangle

\ CheckCollisionPointTriangle with the bool limited to its low byte.

: CheckCollisionPointTriangle ( {%8} {%8} {%8} {%8} -- i )
    rl-CheckCollisionPointTriangle call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionRecs" image-xt constant rl-CheckCollisionRecs

\ CheckCollisionRecs with the bool limited to its low byte.

: CheckCollisionRecs ( {%16} {%16} -- i )
    rl-CheckCollisionRecs call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" CheckCollisionSpheres" image-xt constant rl-CheckCollisionSpheres

\ CheckCollisionSpheres with the bool limited to its low byte.

: CheckCollisionSpheres ( {%12} %f {%12} %f -- i )
    rl-CheckCollisionSpheres call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ColorIsEqual" image-xt constant rl-ColorIsEqual

\ ColorIsEqual with the bool limited to its low byte.

: ColorIsEqual ( u u -- i )
    rl-ColorIsEqual call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" DirectoryExists" image-xt constant rl-DirectoryExists

\ DirectoryExists with the bool limited to its low byte.

: DirectoryExists ( a -- i )
    rl-DirectoryExists call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportAutomationEventList" image-xt constant rl-ExportAutomationEventList

\ ExportAutomationEventList with the bool limited to its low byte.

: ExportAutomationEventList ( {16} a -- i )
    rl-ExportAutomationEventList call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportDataAsCode" image-xt constant rl-ExportDataAsCode

\ ExportDataAsCode with the bool limited to its low byte.

: ExportDataAsCode ( a i a -- i )
    rl-ExportDataAsCode call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportFontAsCode" image-xt constant rl-ExportFontAsCode

\ ExportFontAsCode with the bool limited to its low byte.

: ExportFontAsCode ( {48} a -- i )
    rl-ExportFontAsCode call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportImage" image-xt constant rl-ExportImage

\ ExportImage with the bool limited to its low byte.

: ExportImage ( {24} a -- i )
    rl-ExportImage call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportImageAsCode" image-xt constant rl-ExportImageAsCode

\ ExportImageAsCode with the bool limited to its low byte.

: ExportImageAsCode ( {24} a -- i )
    rl-ExportImageAsCode call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportMesh" image-xt constant rl-ExportMesh

\ ExportMesh with the bool limited to its low byte.

: ExportMesh ( {120} a -- i )
    rl-ExportMesh call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportMeshAsCode" image-xt constant rl-ExportMeshAsCode

\ ExportMeshAsCode with the bool limited to its low byte.

: ExportMeshAsCode ( {120} a -- i )
    rl-ExportMeshAsCode call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportWave" image-xt constant rl-ExportWave

\ ExportWave with the bool limited to its low byte.

: ExportWave ( {24} a -- i )
    rl-ExportWave call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" ExportWaveAsCode" image-xt constant rl-ExportWaveAsCode

\ ExportWaveAsCode with the bool limited to its low byte.

: ExportWaveAsCode ( {24} a -- i )
    rl-ExportWaveAsCode call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" FileExists" image-xt constant rl-FileExists

\ FileExists with the bool limited to its low byte.

: FileExists ( a -- i )
    rl-FileExists call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsAudioDeviceReady" image-xt constant rl-IsAudioDeviceReady

\ IsAudioDeviceReady with the bool limited to its low byte.

: IsAudioDeviceReady ( -- i )
    rl-IsAudioDeviceReady call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsAudioStreamPlaying" image-xt constant rl-IsAudioStreamPlaying

\ IsAudioStreamPlaying with the bool limited to its low byte.

: IsAudioStreamPlaying ( {32} -- i )
    rl-IsAudioStreamPlaying call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsAudioStreamProcessed" image-xt constant rl-IsAudioStreamProcessed

\ IsAudioStreamProcessed with the bool limited to its low byte.

: IsAudioStreamProcessed ( {32} -- i )
    rl-IsAudioStreamProcessed call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsAudioStreamValid" image-xt constant rl-IsAudioStreamValid

\ IsAudioStreamValid with the bool limited to its low byte.

: IsAudioStreamValid ( {32} -- i )
    rl-IsAudioStreamValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsCursorHidden" image-xt constant rl-IsCursorHidden

\ IsCursorHidden with the bool limited to its low byte.

: IsCursorHidden ( -- i )
    rl-IsCursorHidden call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsCursorOnScreen" image-xt constant rl-IsCursorOnScreen

\ IsCursorOnScreen with the bool limited to its low byte.

: IsCursorOnScreen ( -- i )
    rl-IsCursorOnScreen call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsFileDropped" image-xt constant rl-IsFileDropped

\ IsFileDropped with the bool limited to its low byte.

: IsFileDropped ( -- i )
    rl-IsFileDropped call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsFileExtension" image-xt constant rl-IsFileExtension

\ IsFileExtension with the bool limited to its low byte.

: IsFileExtension ( a a -- i )
    rl-IsFileExtension call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsFileNameValid" image-xt constant rl-IsFileNameValid

\ IsFileNameValid with the bool limited to its low byte.

: IsFileNameValid ( a -- i )
    rl-IsFileNameValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsFontValid" image-xt constant rl-IsFontValid

\ IsFontValid with the bool limited to its low byte.

: IsFontValid ( {48} -- i )
    rl-IsFontValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGamepadAvailable" image-xt constant rl-IsGamepadAvailable

\ IsGamepadAvailable with the bool limited to its low byte.

: IsGamepadAvailable ( i -- i )
    rl-IsGamepadAvailable call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGamepadButtonDown" image-xt constant rl-IsGamepadButtonDown

\ IsGamepadButtonDown with the bool limited to its low byte.

: IsGamepadButtonDown ( i i -- i )
    rl-IsGamepadButtonDown call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGamepadButtonPressed" image-xt constant rl-IsGamepadButtonPressed

\ IsGamepadButtonPressed with the bool limited to its low byte.

: IsGamepadButtonPressed ( i i -- i )
    rl-IsGamepadButtonPressed call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGamepadButtonReleased" image-xt constant rl-IsGamepadButtonReleased

\ IsGamepadButtonReleased with the bool limited to its low byte.

: IsGamepadButtonReleased ( i i -- i )
    rl-IsGamepadButtonReleased call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGamepadButtonUp" image-xt constant rl-IsGamepadButtonUp

\ IsGamepadButtonUp with the bool limited to its low byte.

: IsGamepadButtonUp ( i i -- i )
    rl-IsGamepadButtonUp call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsGestureDetected" image-xt constant rl-IsGestureDetected

\ IsGestureDetected with the bool limited to its low byte.

: IsGestureDetected ( u -- i )
    rl-IsGestureDetected call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsImageValid" image-xt constant rl-IsImageValid

\ IsImageValid with the bool limited to its low byte.

: IsImageValid ( {24} -- i )
    rl-IsImageValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsKeyDown" image-xt constant rl-IsKeyDown

\ IsKeyDown with the bool limited to its low byte.

: IsKeyDown ( i -- i )
    rl-IsKeyDown call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsKeyPressed" image-xt constant rl-IsKeyPressed

\ IsKeyPressed with the bool limited to its low byte.

: IsKeyPressed ( i -- i )
    rl-IsKeyPressed call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsKeyPressedRepeat" image-xt constant rl-IsKeyPressedRepeat

\ IsKeyPressedRepeat with the bool limited to its low byte.

: IsKeyPressedRepeat ( i -- i )
    rl-IsKeyPressedRepeat call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsKeyReleased" image-xt constant rl-IsKeyReleased

\ IsKeyReleased with the bool limited to its low byte.

: IsKeyReleased ( i -- i )
    rl-IsKeyReleased call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsKeyUp" image-xt constant rl-IsKeyUp

\ IsKeyUp with the bool limited to its low byte.

: IsKeyUp ( i -- i )
    rl-IsKeyUp call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMaterialValid" image-xt constant rl-IsMaterialValid

\ IsMaterialValid with the bool limited to its low byte.

: IsMaterialValid ( {40} -- i )
    rl-IsMaterialValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsModelAnimationValid" image-xt constant rl-IsModelAnimationValid

\ IsModelAnimationValid with the bool limited to its low byte.

: IsModelAnimationValid ( {120} {56} -- i )
    rl-IsModelAnimationValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsModelValid" image-xt constant rl-IsModelValid

\ IsModelValid with the bool limited to its low byte.

: IsModelValid ( {120} -- i )
    rl-IsModelValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMouseButtonDown" image-xt constant rl-IsMouseButtonDown

\ IsMouseButtonDown with the bool limited to its low byte.

: IsMouseButtonDown ( i -- i )
    rl-IsMouseButtonDown call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMouseButtonPressed" image-xt constant rl-IsMouseButtonPressed

\ IsMouseButtonPressed with the bool limited to its low byte.

: IsMouseButtonPressed ( i -- i )
    rl-IsMouseButtonPressed call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMouseButtonReleased" image-xt constant rl-IsMouseButtonReleased

\ IsMouseButtonReleased with the bool limited to its low byte.

: IsMouseButtonReleased ( i -- i )
    rl-IsMouseButtonReleased call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMouseButtonUp" image-xt constant rl-IsMouseButtonUp

\ IsMouseButtonUp with the bool limited to its low byte.

: IsMouseButtonUp ( i -- i )
    rl-IsMouseButtonUp call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMusicStreamPlaying" image-xt constant rl-IsMusicStreamPlaying

\ IsMusicStreamPlaying with the bool limited to its low byte.

: IsMusicStreamPlaying ( {56} -- i )
    rl-IsMusicStreamPlaying call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsMusicValid" image-xt constant rl-IsMusicValid

\ IsMusicValid with the bool limited to its low byte.

: IsMusicValid ( {56} -- i )
    rl-IsMusicValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsPathFile" image-xt constant rl-IsPathFile

\ IsPathFile with the bool limited to its low byte.

: IsPathFile ( a -- i )
    rl-IsPathFile call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsRenderTextureValid" image-xt constant rl-IsRenderTextureValid

\ IsRenderTextureValid with the bool limited to its low byte.

: IsRenderTextureValid ( {44} -- i )
    rl-IsRenderTextureValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsShaderValid" image-xt constant rl-IsShaderValid

\ IsShaderValid with the bool limited to its low byte.

: IsShaderValid ( {16} -- i )
    rl-IsShaderValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsSoundPlaying" image-xt constant rl-IsSoundPlaying

\ IsSoundPlaying with the bool limited to its low byte.

: IsSoundPlaying ( {40} -- i )
    rl-IsSoundPlaying call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsSoundValid" image-xt constant rl-IsSoundValid

\ IsSoundValid with the bool limited to its low byte.

: IsSoundValid ( {40} -- i )
    rl-IsSoundValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsTextureValid" image-xt constant rl-IsTextureValid

\ IsTextureValid with the bool limited to its low byte.

: IsTextureValid ( {20} -- i )
    rl-IsTextureValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWaveValid" image-xt constant rl-IsWaveValid

\ IsWaveValid with the bool limited to its low byte.

: IsWaveValid ( {24} -- i )
    rl-IsWaveValid call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowFocused" image-xt constant rl-IsWindowFocused

\ IsWindowFocused with the bool limited to its low byte.

: IsWindowFocused ( -- i )
    rl-IsWindowFocused call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowFullscreen" image-xt constant rl-IsWindowFullscreen

\ IsWindowFullscreen with the bool limited to its low byte.

: IsWindowFullscreen ( -- i )
    rl-IsWindowFullscreen call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowHidden" image-xt constant rl-IsWindowHidden

\ IsWindowHidden with the bool limited to its low byte.

: IsWindowHidden ( -- i )
    rl-IsWindowHidden call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowMaximized" image-xt constant rl-IsWindowMaximized

\ IsWindowMaximized with the bool limited to its low byte.

: IsWindowMaximized ( -- i )
    rl-IsWindowMaximized call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowMinimized" image-xt constant rl-IsWindowMinimized

\ IsWindowMinimized with the bool limited to its low byte.

: IsWindowMinimized ( -- i )
    rl-IsWindowMinimized call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowReady" image-xt constant rl-IsWindowReady

\ IsWindowReady with the bool limited to its low byte.

: IsWindowReady ( -- i )
    rl-IsWindowReady call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowResized" image-xt constant rl-IsWindowResized

\ IsWindowResized with the bool limited to its low byte.

: IsWindowResized ( -- i )
    rl-IsWindowResized call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" IsWindowState" image-xt constant rl-IsWindowState

\ IsWindowState with the bool limited to its low byte.

: IsWindowState ( u -- i )
    rl-IsWindowState call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" SaveFileData" image-xt constant rl-SaveFileData

\ SaveFileData with the bool limited to its low byte.

: SaveFileData ( a a i -- i )
    rl-SaveFileData call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" SaveFileText" image-xt constant rl-SaveFileText

\ SaveFileText with the bool limited to its low byte.

: SaveFileText ( a a -- i )
    rl-SaveFileText call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" TextIsEqual" image-xt constant rl-TextIsEqual

\ TextIsEqual with the bool limited to its low byte.

: TextIsEqual ( a a -- i )
    rl-TextIsEqual call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" WindowShouldClose" image-xt constant rl-WindowShouldClose

\ WindowShouldClose with the bool limited to its low byte.

: WindowShouldClose ( -- i )
    rl-WindowShouldClose call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" rlCheckRenderBatchLimit" image-xt constant rl-rlCheckRenderBatchLimit

\ rlCheckRenderBatchLimit with the bool limited to its low byte.

: rlCheckRenderBatchLimit ( i -- i )
    rl-rlCheckRenderBatchLimit call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" rlEnableVertexArray" image-xt constant rl-rlEnableVertexArray

\ rlEnableVertexArray with the bool limited to its low byte.

: rlEnableVertexArray ( u -- i )
    rl-rlEnableVertexArray call-xt $ff and ;

\ Remember the unmasked wrapper before the Forth word replaces it.

s" rlFramebufferComplete" image-xt constant rl-rlFramebufferComplete

\ rlFramebufferComplete with the bool limited to its low byte.

: rlFramebufferComplete ( u -- i )
    rl-rlFramebufferComplete call-xt $ff and ;

