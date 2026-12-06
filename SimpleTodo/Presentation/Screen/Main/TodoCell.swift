//
//  MainCell.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/06.
//

import UIKit

final class TodoCell: UITableViewCell {
    @IBOutlet weak var label: UILabel!
    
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
    
    // TODO: 置き換え
//    func configure(_ item: Todo) {
//        self.label.text = item.title
//    }
    
}
