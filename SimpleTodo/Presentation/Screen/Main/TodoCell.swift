//
//  MainCell.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/06.
//

import UIKit

final class TodoCell: UITableViewCell {
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var checkButton: UIButton!
    
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    func configure(_ item: Todo) {
        let checkButtonImage = item.completed ?
        UIImage(systemName: "checkmark.circle") :
        UIImage(systemName: "circle")

        self.label.text = item.title
        self.checkButton.setImage(checkButtonImage, for: .normal)
    }
    
}
