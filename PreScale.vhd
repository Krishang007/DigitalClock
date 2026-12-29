Library ieee;
Use ieee.std_logic_1164.all;
Use ieee.numeric_std.all;

Entity PreScale Is

Generic (Data_Width : Integer := 25);

Port( Clkin : In STD_LOGIC;
		Clkout : Out STD_LOGIC);
End PreScale;

Architecture Behaviour Of PreScale Is

--25 bit internal counter

Signal count: Unsigned(Data_Width - 1 downto 0):= (others => '0');

Begin

Process(Clkin)
Begin
If rising_edge(Clkin) Then
count <= count + 1;
End If;
End Process;

--connect the most significant bit to the output, aa this is the slowest bit

Clkout <= count(Data_Width - 1);

End Behaviour;
		
