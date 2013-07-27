#!/usr/bin/perl -w
if(!$ARGV[0] || !$ARGV[1] || !$ARGV[2])
{
	print "\nUsage : <perl> batch_replacer.pl <input file> <output file> <dictionary file>\n\n";
	print "Separator in dictionary file is a tabulation";
	print "Tags to replace in template file must be typed between '#'";
	die;
}
$InputFile = $ARGV[0];
$OutputFile = $ARGV[1];
$DictionaryFile = $ARGV[2];

#builds dictionary
open DICT, "type $DictionaryFile |";
while (<DICT>)
{
	if(/([^\t]+)\t([^\t\n]+)/) 	#detects tabulation separator and stocks key and value in backreferences
	{
		if($2 ne "#none#")
		{
			$trad{$1} = $2;			#builds $trad hashtable
		}
		else
		{
			$trad{$1} = "";			#builds $trad hashtable, special case for empty string
		}
	}
}
close DICT;

open OUTPUT, ">".$OutputFile;
open INPUT, $InputFile;
while (<INPUT>)
{
	if(/(.*)/)	#catches input line in backreference
	{
		$buffer=$1;
	}
	
	if(/.*(#[\w_]+#).*/) #optimization : searches if line contains something that looks like a replace tag
	{
		$word=$1;
		if (exists $trad{$word})
		{
			$buffer=~s/$word/$trad{$word}/g;	#substitutes each word by its translation in current line greedily
												#(to be sure every occurence is substituted
		}
	}
	print OUTPUT $buffer."\n";
}
close INPUT;
close OUTPUT;


