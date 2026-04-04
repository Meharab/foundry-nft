//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {console, Test} from "forge-std/Test.sol";
import {MoodNFT} from "../../src/MoodNft.sol";
import {DeployMoodNFT} from "../../script/DeployMoodNft.s.sol";

contract MoodNFTIntegrationsTest is Test {
    MoodNFT moodNft;
    address USER = makeAddr("USER");
    DeployMoodNFT deployer;

    string public constant HAPPY_SVG_IMAGE_URI = 
        "data:image/svg+xml;base64,PHN2ZwogIHZpZXdCb3g9IjAgMCAyMDAgMjAwIgogIHdpZHRoPSI0MDAiCiAgaGVpZ2h0PSI0MDAiCiAgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIgo+CiAgPGNpcmNsZQogICAgY3g9IjEwMCIKICAgIGN5PSIxMDAiCiAgICBmaWxsPSJ5ZWxsb3ciCiAgICByPSI3OCIKICAgIHN0cm9rZT0iYmxhY2siCiAgICBzdHJva2Utd2lkdGg9IjMiCiAgLz4KICA8ZyBjbGFzcz0iZXllcyI+CiAgICA8Y2lyY2xlIGN4PSI2MSIgY3k9IjgyIiByPSIxMiIgLz4KICAgIDxjaXJjbGUgY3g9IjEyNyIgY3k9IjgyIiByPSIxMiIgLz4KICA8L2c+CiAgPHBhdGgKICAgIGQ9Im0xMzYuODEgMTE2LjUzYy42OSAyNi4xNy02NC4xMSA0Mi04MS41Mi0uNzMiCiAgICBzdHlsZT0iZmlsbDpub25lOyBzdHJva2U6IGJsYWNrOyBzdHJva2Utd2lkdGg6IDM7IgogIC8+Cjwvc3ZnPg==";

    string public constant SAD_SVG_IMAGE_URI = 
        "data:image/svg+xml;base64,PHN2ZwogIHZpZXdCb3g9IjAgMCAyMDAgMjAwIgogIHdpZHRoPSI0MDAiCiAgaGVpZ2h0PSI0MDAiCiAgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIgo+CiAgPGNpcmNsZQogICAgY3g9IjEwMCIKICAgIGN5PSIxMDAiCiAgICBmaWxsPSJyZWQiCiAgICByPSI3OCIKICAgIHN0cm9rZT0iYmxhY2siCiAgICBzdHJva2Utd2lkdGg9IjMiCiAgLz4KICA8ZyBjbGFzcz0iZXllcyI+CiAgICA8Y2lyY2xlIGN4PSI2MSIgY3k9IjgyIiByPSIxMiIgLz4KICAgIDxjaXJjbGUgY3g9IjEyNyIgY3k9IjgyIiByPSIxMiIgLz4KICA8L2c+CiAgPHBhdGgKICAgIGQ9Im0xMzYuODEgMTE2LjUzYy42OSAyNi4xNy02NC4xMSA0Mi04MS41Mi0uNzMiCiAgICBzdHlsZT0iZmlsbDpub25lOyBzdHJva2U6IGJsYWNrOyBzdHJva2Utd2lkdGg6IDM7IgogIC8+Cjwvc3ZnPg==";

    string public constant SAD_SVG_URI = 
        "data:application/json;base64,eyJuYW1lOiAiTW9vZCBORlQiLCBkZXNjcmlwdGlvbjogIkFuIE5GVCB0aGF0IHJlZmxlY3RzIHlvdXIgbW9vZCEiLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiTW9vZCIsICJ2YWx1ZSI6IDEwMH1dLCAiaW1hZ2UiOiBkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJad29nSUhacFpYZENiM2c5SWpBZ01DQXlNREFnTWpBd0lnb2dJSGRwWkhSb1BTSTBNREFpQ2lBZ2FHVnBaMmgwUFNJME1EQWlDaUFnZUcxc2JuTTlJbWgwZEhBNkx5OTNkM2N1ZHpNdWIzSm5Mekl3TURBdmMzWm5JZ28rQ2lBZ1BHTnBjbU5zWlFvZ0lDQWdZM2c5SWpFd01DSUtJQ0FnSUdONVBTSXhNREFpQ2lBZ0lDQm1hV3hzUFNKNVpXeHNiM2NpQ2lBZ0lDQnlQU0kzT0NJS0lDQWdJSE4wY205clpUMGlZbXhoWTJzaUNpQWdJQ0J6ZEhKdmEyVXRkMmxrZEdnOUlqTWlDaUFnTHo0S0lDQThaeUJqYkdGemN6MGlaWGxsY3lJK0NpQWdJQ0E4WTJseVkyeGxJR040UFNJMk1TSWdZM2s5SWpneUlpQnlQU0l4TWlJZ0x6NEtJQ0FnSUR4amFYSmpiR1VnWTNnOUlqRXlOeUlnWTNrOUlqZ3lJaUJ5UFNJeE1pSWdMejRLSUNBOEwyYytDaUFnUEhCaGRHZ0tJQ0FnSUdROUltMHhNell1T0RFZ01URTJMalV6WXk0Mk9TQXlOaTR4TnkwMk5DNHhNU0EwTWkwNE1TNDFNaTB1TnpNaUNpQWdJQ0J6ZEhsc1pUMGlabWxzYkRwdWIyNWxPeUJ6ZEhKdmEyVTZJR0pzWVdOck95QnpkSEp2YTJVdGQybGtkR2c2SURNN0lnb2dJQzgrQ2p3dmMzWm5QZz09In0=";

    function setUp() public {
        deployer = new DeployMoodNFT();
        moodNft = deployer.run();
    }

    function testViewTokenURIIntegration() public {
        vm.prank(USER);
        moodNft.mintNft();
        console.log(moodNft.tokenURI(0));
    }

    function testFlipMoodIntegration() public {
        vm.prank(USER);
        moodNft.mintNft();

        vm.prank(USER);
        moodNft.flipMood(0);
        console.log("After flip: ", moodNft.tokenURI(0));
        
        assertEq(
            keccak256(abi.encodePacked(moodNft.tokenURI(0))), 
            keccak256(abi.encodePacked(SAD_SVG_URI))
        );
    }
}